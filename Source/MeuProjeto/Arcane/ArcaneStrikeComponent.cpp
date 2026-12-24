#include "ArcaneStrikeComponent.h"

#include "CollisionQueryParams.h"
#include "DrawDebugHelpers.h"
#include "Engine/OverlapResult.h"
#include "Engine/World.h"

namespace
{
	void ClearStrikeTimer(UWorld* World, FTimerHandle& Timer)
	{
		if (World && Timer.IsValid())
		{
			World->GetTimerManager().ClearTimer(Timer);
		}
		Timer.Invalidate();
	}
}

UArcaneHurtboxComponent::UArcaneHurtboxComponent()
{
	InitBoxExtent(FVector(40.f, 40.f, 86.f));
	SetCollisionEnabled(ECollisionEnabled::QueryOnly);
	SetCollisionObjectType(ECC_WorldDynamic);
	SetCollisionResponseToAllChannels(ECR_Ignore);
	SetGenerateOverlapEvents(false);
}

FGuid UArcaneStrikeComponent::OpenStrike(const FArcaneStrikeDefinition& Definition)
{
	UWorld* World = GetWorld();
	AActor* Owner = GetOwner();
	if (!World || !IsValid(Owner) || !Owner->HasAuthority() || ExecutionId.IsValid() ||
		Definition.OriginOffset.ContainsNaN() || Definition.RotationOffset.ContainsNaN() ||
		!FMath::IsFinite(Definition.Reach) || Definition.Reach <= 0.f ||
		!FMath::IsFinite(Definition.HalfWidth) || Definition.HalfWidth <= 0.f ||
		!FMath::IsFinite(Definition.HalfHeight) || Definition.HalfHeight <= 0.f ||
		!FMath::IsFinite(Definition.ActiveSeconds) || Definition.ActiveSeconds <= 0.f)
	{
		return {};
	}

	ActiveStrike = Definition;
	ExecutionId = FGuid::NewGuid();
	const FGuid OpenedId = ExecutionId;
	EndTime = World->GetTimeSeconds() + Definition.ActiveSeconds;
	World->GetTimerManager().SetTimer(SampleTimer, this, &UArcaneStrikeComponent::SampleStrike,
		FMath::Min(Definition.ActiveSeconds, 0.02f), true);
	SampleStrike();
	return OpenedId;
}

void UArcaneStrikeComponent::CloseStrike()
{
	if (!ExecutionId.IsValid())
	{
		return;
	}
	const FGuid ClosedId = ExecutionId;
	const int32 ContactCount = RegisteredTargets.Num();
	ExecutionId.Invalidate();
	RegisteredTargets.Reset();
	ClearStrikeTimer(GetWorld(), SampleTimer);
	OnWindowEnded.Broadcast(ClosedId, ContactCount);
}

void UArcaneStrikeComponent::EndPlay(const EEndPlayReason::Type EndPlayReason)
{
	// PIE cleanup can call EndPlay after the component has lost its world.
	ClearStrikeTimer(GetWorld(), SampleTimer);
	ExecutionId.Invalidate();
	RegisteredTargets.Reset();
	Super::EndPlay(EndPlayReason);
}

void UArcaneStrikeComponent::SampleStrike()
{
	if (!ExecutionId.IsValid())
	{
		return;
	}
	UWorld* World = GetWorld();
	AActor* Owner = GetOwner();
	if (!World || !IsValid(Owner))
	{
		CloseStrike();
		return;
	}
	if (World->GetTimeSeconds() >= EndTime)
	{
		CloseStrike();
		return;
	}

	const FQuat Rotation = Owner->GetActorQuat() * ActiveStrike.RotationOffset.Quaternion();
	const FVector Origin = Owner->GetActorTransform().TransformPositionNoScale(ActiveStrike.OriginOffset);
	const FVector Extent(ActiveStrike.Reach * 0.5f, ActiveStrike.HalfWidth, ActiveStrike.HalfHeight);
	const FVector Center = Origin + Rotation.GetForwardVector() * Extent.X;
	FCollisionQueryParams Query(SCENE_QUERY_STAT(ArcaneStrike), false, Owner);
	TArray<FOverlapResult> Overlaps;
	World->OverlapMultiByObjectType(Overlaps, Center, Rotation, FCollisionObjectQueryParams(ECC_WorldDynamic),
		FCollisionShape::MakeBox(Extent), Query);

	const FGuid SampledId = ExecutionId;
	bool bNewContact = false;
	for (const FOverlapResult& Overlap : Overlaps)
	{
		const UArcaneHurtboxComponent* Hurtbox = Cast<UArcaneHurtboxComponent>(Overlap.GetComponent());
		AActor* Candidate = Overlap.GetActor();
		if (!Hurtbox || !IsValid(Candidate) || Candidate == Owner || Candidate->IsHidden() ||
			Candidate->IsActorBeingDestroyed() || RegisteredTargets.Contains(Candidate) ||
			(!ActiveStrike.RequiredTargetTag.IsNone() && !Candidate->ActorHasTag(ActiveStrike.RequiredTargetTag)))
		{
			continue;
		}

		FCollisionQueryParams ObstructionQuery(SCENE_QUERY_STAT(ArcaneStrikeObstruction), false, Owner);
		ObstructionQuery.AddIgnoredActor(Candidate);
		if (World->LineTraceTestByChannel(Origin, Hurtbox->GetComponentLocation(), ECC_Visibility, ObstructionQuery))
		{
			continue;
		}

		RegisteredTargets.Add(Candidate);
		bNewContact = true;
		const FArcaneStrikeDefinition ContactStrike = ActiveStrike;
		OnContact.Broadcast(Candidate, ContactStrike, SampledId);
		if (ExecutionId != SampledId)
		{
			return;
		}
	}

	if (bDrawStrikeDebug)
	{
		DrawDebugBox(World, Center, Extent, Rotation, bNewContact ? FColor::Green : FColor::Yellow,
			false, 0.14f, 0, 1.5f);
	}
}
