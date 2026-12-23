#include "ArcanePrototypeCharacter.h"

#include "CollisionQueryParams.h"
#include "Engine/LocalPlayer.h"
#include "Engine/World.h"
#include "EngineUtils.h"
#include "EnhancedInputComponent.h"
#include "EnhancedInputSubsystems.h"
#include "GameFramework/CharacterMovementComponent.h"
#include "GameFramework/PlayerController.h"
#include "GameFramework/SpringArmComponent.h"
#include "InputAction.h"
#include "InputMappingContext.h"

AArcanePrototypeCharacter::AArcanePrototypeCharacter()
{
	GetCameraBoom()->bDoCollisionTest = true;
}

void AArcanePrototypeCharacter::BeginPlay()
{
	Super::BeginPlay();

	ExplorationWalkSpeed = GetCharacterMovement()->MaxWalkSpeed;
	bExplorationOrientsToMovement = GetCharacterMovement()->bOrientRotationToMovement;
	ExplorationCameraDistance = GetCameraBoom()->TargetArmLength;
	ExplorationCameraOffset = GetCameraBoom()->TargetOffset;
	GetCameraBoom()->AddTickPrerequisiteActor(this);
}

void AArcanePrototypeCharacter::EndPlay(const EEndPlayReason::Type EndPlayReason)
{
	RemoveCombatMapping();
	Super::EndPlay(EndPlayReason);
}

void AArcanePrototypeCharacter::UnPossessed()
{
	if (GameplayState == EArcaneGameplayState::Combat)
	{
		ExitCombat();
	}
	RemoveCombatMapping();
	Super::UnPossessed();
}

void AArcanePrototypeCharacter::SetupPlayerInputComponent(UInputComponent* PlayerInputComponent)
{
	Super::SetupPlayerInputComponent(PlayerInputComponent);

	UEnhancedInputComponent* EnhancedInput = Cast<UEnhancedInputComponent>(PlayerInputComponent);
	const APlayerController* PlayerController = Cast<APlayerController>(GetController());
	if (!EnhancedInput || !ToggleCombatAction || !PlayerController)
	{
		return;
	}

	EnhancedInput->BindAction(ToggleCombatAction, ETriggerEvent::Started, this,
		&AArcanePrototypeCharacter::ToggleCombatMode);

	if (CombatMappingContext)
	{
		RemoveCombatMapping();
		if (UEnhancedInputLocalPlayerSubsystem* Subsystem =
			ULocalPlayer::GetSubsystem<UEnhancedInputLocalPlayerSubsystem>(PlayerController->GetLocalPlayer()))
		{
			Subsystem->AddMappingContext(CombatMappingContext, 1);
			MappingSubsystem = Subsystem;
		}
	}
}

void AArcanePrototypeCharacter::RemoveCombatMapping()
{
	if (UEnhancedInputLocalPlayerSubsystem* Subsystem = MappingSubsystem.Get())
	{
		Subsystem->RemoveMappingContext(CombatMappingContext);
	}
	MappingSubsystem.Reset();
}

bool AArcanePrototypeCharacter::IsValidOpponent(const ACharacter* Candidate) const
{
	return IsValid(Candidate) && Candidate != this && !Candidate->IsActorBeingDestroyed() &&
		!Candidate->IsHidden() && Candidate->GetWorld() == GetWorld() && Candidate->ActorHasTag(OpponentTag) &&
		FVector::DistSquared(GetActorLocation(), Candidate->GetActorLocation()) <= FMath::Square(MaximumLockDistance);
}

ACharacter* AArcanePrototypeCharacter::FindOpponent() const
{
	ACharacter* ClosestOpponent = nullptr;
	double ClosestDistanceSquared = TNumericLimits<double>::Max();
	for (TActorIterator<ACharacter> It(GetWorld()); It; ++It)
	{
		if (IsValidOpponent(*It))
		{
			const double DistanceSquared = FVector::DistSquared(GetActorLocation(), It->GetActorLocation());
			if (DistanceSquared < ClosestDistanceSquared)
			{
				ClosestOpponent = *It;
				ClosestDistanceSquared = DistanceSquared;
			}
		}
	}
	return ClosestOpponent;
}

ACharacter* AArcanePrototypeCharacter::GetLockedTarget() const
{
	ACharacter* Target = LockedTarget.Get();
	return IsValidOpponent(Target) ? Target : nullptr;
}

void AArcanePrototypeCharacter::ToggleCombatMode()
{
	if (GameplayState == EArcaneGameplayState::Combat)
	{
		ExitCombat();
		return;
	}

	if (ACharacter* Opponent = FindOpponent())
	{
		LockedTarget = Opponent;
		GameplayState = EArcaneGameplayState::Combat;
		GetCharacterMovement()->MaxWalkSpeed = CombatWalkSpeed;
		GetCharacterMovement()->bOrientRotationToMovement = false;
		OnGameplayStateChanged.Broadcast(GameplayState, Opponent);
	}
}

void AArcanePrototypeCharacter::ExitCombat()
{
	LockedTarget.Reset();
	GameplayState = EArcaneGameplayState::Exploration;
	GetCharacterMovement()->MaxWalkSpeed = ExplorationWalkSpeed;
	GetCharacterMovement()->bOrientRotationToMovement = bExplorationOrientsToMovement;
	OnGameplayStateChanged.Broadcast(GameplayState, nullptr);
}

void AArcanePrototypeCharacter::DoMove(float Right, float Forward)
{
	const ACharacter* Target = GetLockedTarget();
	if (!Target)
	{
		Super::DoMove(Right, Forward);
		return;
	}

	const FVector TowardTarget = (Target->GetActorLocation() - GetActorLocation()).GetSafeNormal2D(
		UE_SMALL_NUMBER, GetActorForwardVector().GetSafeNormal2D());
	const FVector AlongTarget = FVector::CrossProduct(FVector::UpVector, TowardTarget);
	AddMovementInput(TowardTarget, Forward);
	AddMovementInput(AlongTarget, Right);
}

void AArcanePrototypeCharacter::DoLook(float Yaw, float Pitch)
{
	if (GameplayState == EArcaneGameplayState::Exploration)
	{
		Super::DoLook(Yaw, Pitch);
	}
}

void AArcanePrototypeCharacter::Tick(float DeltaSeconds)
{
	Super::Tick(DeltaSeconds);

	if (const ACharacter* Target = GetLockedTarget())
	{
		UpdateCombatView(*Target, DeltaSeconds);
		return;
	}
	if (GameplayState == EArcaneGameplayState::Combat)
	{
		ExitCombat();
	}

	USpringArmComponent* Boom = GetCameraBoom();
	if (Boom->TargetOffset.Equals(ExplorationCameraOffset, 0.1f) &&
		FMath::IsNearlyEqual(Boom->TargetArmLength, ExplorationCameraDistance, 0.1f))
	{
		Boom->TargetOffset = ExplorationCameraOffset;
		Boom->TargetArmLength = ExplorationCameraDistance;
		return;
	}
	UpdateCameraBoom(ExplorationCameraOffset, ExplorationCameraDistance, DeltaSeconds, nullptr);
}

void AArcanePrototypeCharacter::UpdateCombatView(const ACharacter& Target, float DeltaSeconds)
{
	const FVector Separation = Target.GetActorLocation() - GetActorLocation();
	const FVector TowardTarget = Separation.GetSafeNormal2D(UE_SMALL_NUMBER, GetActorForwardVector().GetSafeNormal2D());
	const float TargetYaw = TowardTarget.Rotation().Yaw;
	const float FighterYaw = FMath::FixedTurn(GetActorRotation().Yaw, TargetYaw, CombatTurnRate * DeltaSeconds);
	SetActorRotation(FRotator(0.f, FighterYaw, 0.f));

	if (AController* OwningController = GetController())
	{
		const FRotator CombatView(CombatCameraPitch, TargetYaw + CombatCameraYawOffset, 0.f);
		OwningController->SetControlRotation(FMath::RInterpTo(OwningController->GetControlRotation(), CombatView,
			DeltaSeconds, CameraInterpolationSpeed));
	}

	const FVector FocusOffset = Separation * CombatFocusWeight + FVector(0.f, 0.f, CombatFocusHeight);
	const float ArmLength = FMath::Clamp(MinimumCombatCameraDistance +
		static_cast<float>(Separation.Size()) * CombatDistancePerUnitSeparation,
		MinimumCombatCameraDistance, FMath::Max(MinimumCombatCameraDistance, MaximumCombatCameraDistance));
	UpdateCameraBoom(FocusOffset, ArmLength, DeltaSeconds, &Target);
}

void AArcanePrototypeCharacter::UpdateCameraBoom(const FVector& DesiredOffset, float DesiredLength, float DeltaSeconds,
	const AActor* Target)
{
	USpringArmComponent* Boom = GetCameraBoom();
	FVector FocusOffset = FMath::VInterpTo(Boom->TargetOffset, DesiredOffset, DeltaSeconds, CameraInterpolationSpeed);
	if (Target && Boom->bDoCollisionTest && !FocusOffset.IsNearlyZero())
	{
		// Keep the moving framing pivot on our side of obstacles before the arm tests its own camera path.
		const FVector Origin = GetActorLocation();
		FCollisionQueryParams Params(SCENE_QUERY_STAT(ArcaneCameraPivot), false, this);
		Params.AddIgnoredActor(Target);
		FHitResult Hit;
		if (GetWorld()->SweepSingleByChannel(Hit, Origin, Origin + FocusOffset, FQuat::Identity,
			Boom->ProbeChannel, FCollisionShape::MakeSphere(Boom->ProbeSize), Params))
		{
			FocusOffset *= FMath::Max(0.f, Hit.Time - 0.01f);
		}
	}

	Boom->TargetOffset = FocusOffset;
	Boom->TargetArmLength = FMath::FInterpTo(Boom->TargetArmLength, DesiredLength, DeltaSeconds, CameraInterpolationSpeed);
}
