#include "ArcaneStrikeComponent.h"

#if WITH_DEV_AUTOMATION_TESTS

#include "ArcaneSprint02Character.h"
#include "Engine/Engine.h"
#include "Engine/World.h"
#include "Misc/AutomationTest.h"
#include "Misc/ScopeExit.h"

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FArcaneStrikeWindowTest, "ProjectArcane.Prototype.StrikeWindow",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::ProductFilter)

bool FArcaneStrikeWindowTest::RunTest(const FString& Parameters)
{
	UWorld* World = UWorld::CreateWorld(EWorldType::Game, false);
	if (!TestNotNull(TEXT("Strike test world"), World))
	{
		return false;
	}
	GEngine->CreateNewWorldContext(EWorldType::Game).SetCurrentWorld(World);
	ON_SCOPE_EXIT
	{
		World->DestroyWorld(false);
		GEngine->DestroyWorldContext(World);
	};

	AActor* Attacker = World->SpawnActor<AActor>();
	AActor* Target = World->SpawnActor<AActor>();
	UArcaneHurtboxComponent* AttackerHurtbox = NewObject<UArcaneHurtboxComponent>(Attacker);
	UArcaneHurtboxComponent* TargetHurtbox = NewObject<UArcaneHurtboxComponent>(Target);
	UArcaneHurtboxComponent* SecondTargetHurtbox = NewObject<UArcaneHurtboxComponent>(Target);
	Attacker->SetRootComponent(AttackerHurtbox);
	Target->SetRootComponent(TargetHurtbox);
	SecondTargetHurtbox->SetupAttachment(TargetHurtbox);
	AttackerHurtbox->RegisterComponent();
	TargetHurtbox->RegisterComponent();
	SecondTargetHurtbox->RegisterComponent();

	UArcaneStrikeComponent* Strike = NewObject<UArcaneStrikeComponent>(Attacker);
	Strike->RegisterComponent();
	int32 ContactCount = 0;
	Strike->OnContact.AddLambda([this, &ContactCount, Target](AActor* Hit, const FArcaneStrikeDefinition&, FGuid)
	{
		TestEqual(TEXT("Only target actor is reported"), Hit, Target);
		++ContactCount;
	});
	ON_SCOPE_EXIT { Strike->OnContact.Clear(); };

	FArcaneStrikeDefinition Definition;
	Definition.RequiredTargetTag = TEXT("TestOpponent");
	Attacker->Tags.Add(Definition.RequiredTargetTag);
	Target->Tags.Add(Definition.RequiredTargetTag);
	Target->SetActorLocation(FVector(900.f, 0.f, 0.f));
	const FGuid Miss = Strike->OpenStrike(Definition);
	TestTrue(TEXT("Valid window is opened"), Miss.IsValid());
	TestEqual(TEXT("Self and out-of-range target excluded"), ContactCount, 0);
	TestFalse(TEXT("A window cannot be restarted while active"), Strike->OpenStrike(Definition).IsValid());

	Target->SetActorLocation(FVector(120.f, 0.f, 0.f));
	Target->Tags.Reset();
	Strike->SampleStrike();
	TestEqual(TEXT("Target rejected by eligibility tag"), ContactCount, 0);
	Target->Tags.Add(Definition.RequiredTargetTag);
	Strike->SampleStrike();
	Strike->SampleStrike();
	TestEqual(TEXT("Two hurtboxes and repeated samples yield one hit per actor"), ContactCount, 1);

	Strike->CloseStrike();
	Strike->SampleStrike();
	TestEqual(TEXT("Closed window cannot report a contact"), ContactCount, 1);
	const FGuid FollowUp = Strike->OpenStrike(Definition);
	TestTrue(TEXT("A distinct execution ID permits a separate strike"), FollowUp.IsValid() && FollowUp != Miss);
	TestEqual(TEXT("Follow-up strike registers another legitimate hit"), ContactCount, 2);

	Target->SetActorLocation(FVector(900.f, 0.f, 0.f));
	World->Tick(LEVELTICK_TimeOnly, Definition.ActiveSeconds * 2.f);
	Target->SetActorLocation(FVector(120.f, 0.f, 0.f));
	Strike->SampleStrike();
	TestEqual(TEXT("Expired strike cannot contact a target"), ContactCount, 2);
	TestTrue(TEXT("A new strike can open after expiration"), Strike->OpenStrike(Definition).IsValid());
	TestEqual(TEXT("New window registers the contact"), ContactCount, 3);
	Strike->CloseStrike();
	return true;
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FArcaneCombatantIntegrationTest, "ProjectArcane.Prototype.Combat.CombatantIntegration",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::ProductFilter)

bool FArcaneCombatantIntegrationTest::RunTest(const FString& Parameters)
{
	UWorld* World = UWorld::CreateWorld(EWorldType::Game, false);
	if (!TestNotNull(TEXT("Combatant integration test world"), World))
	{
		return false;
	}
	GEngine->CreateNewWorldContext(EWorldType::Game).SetCurrentWorld(World);
	ON_SCOPE_EXIT
	{
		World->DestroyWorld(false);
		GEngine->DestroyWorldContext(World);
	};

	FActorSpawnParameters SpawnParameters;
	SpawnParameters.SpawnCollisionHandlingOverride = ESpawnActorCollisionHandlingMethod::AlwaysSpawn;
	AArcaneSprint02Character* Attacker = World->SpawnActor<AArcaneSprint02Character>(
		FVector::ZeroVector, FRotator::ZeroRotator, SpawnParameters);
	AArcaneSprint02Character* Target = World->SpawnActor<AArcaneSprint02Character>(
		FVector(900.f, 0.f, 0.f), FRotator::ZeroRotator, SpawnParameters);
	if (!TestNotNull(TEXT("Native attacker"), Attacker) || !TestNotNull(TEXT("Native target"), Target))
	{
		return false;
	}
	Attacker->DispatchBeginPlay();
	Target->DispatchBeginPlay();

	const UArcaneCombatAttributes* Attributes = Target->GetCombatAttributes();
	TestEqual(TEXT("Combatant initializes health through GAS"), Attributes->GetHealth(), 1000.f);
	TestEqual(TEXT("Combatant initializes mana through GAS"), Attributes->GetMana(), 100.f);

	UArcaneStrikeComponent* Strike = Attacker->FindComponentByClass<UArcaneStrikeComponent>();
	if (!TestNotNull(TEXT("Native strike component"), Strike))
	{
		return false;
	}
	const FArcaneStrikeDefinition Definition;
	Strike->OpenStrike(Definition);
	TestEqual(TEXT("Distant target does not take damage"), Attributes->GetHealth(), 1000.f);
	Target->SetActorLocation(FVector(120.f, 0.f, 0.f));
	Strike->SampleStrike();
	Strike->SampleStrike();
	TestTrue(TEXT("Hurtbox contact reaches the character ASC once"),
		FMath::IsNearlyEqual(Attributes->GetHealth(), 1000.f - 100.f / 1.5f, 0.01f));
	TestEqual(TEXT("No damage to source combatant"), Attacker->GetCombatAttributes()->GetHealth(), 1000.f);
	Strike->CloseStrike();
	return true;
}

#endif
