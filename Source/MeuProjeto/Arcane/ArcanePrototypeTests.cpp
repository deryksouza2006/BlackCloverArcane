#include "ArcanePrototypeCharacter.h"

#if WITH_DEV_AUTOMATION_TESTS

#include "Engine/World.h"
#include "GameFramework/SpringArmComponent.h"
#include "Misc/AutomationTest.h"
#include "Misc/ScopeExit.h"

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FArcanePrototypeEncounterTest, "ProjectArcane.Prototype.EncounterAndLockOn",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::ProductFilter)

bool FArcanePrototypeEncounterTest::RunTest(const FString& Parameters)
{
	UWorld* World = UWorld::CreateWorld(EWorldType::Game, false);
	if (!TestNotNull(TEXT("Transient test world"), World))
	{
		return false;
	}
	ON_SCOPE_EXIT { World->DestroyWorld(false); };

	FActorSpawnParameters SpawnParameters;
	SpawnParameters.SpawnCollisionHandlingOverride = ESpawnActorCollisionHandlingMethod::AlwaysSpawn;
	AArcanePrototypeCharacter* Player = World->SpawnActor<AArcanePrototypeCharacter>(
		FVector::ZeroVector, FRotator::ZeroRotator, SpawnParameters);
	ACharacter* Bystander = World->SpawnActor<ACharacter>(
		FVector(150.f, 0.f, 0.f), FRotator::ZeroRotator, SpawnParameters);
	ACharacter* Opponent = World->SpawnActor<ACharacter>(
		FVector(500.f, 0.f, 0.f), FRotator::ZeroRotator, SpawnParameters);
	ACharacter* FurtherOpponent = World->SpawnActor<ACharacter>(
		FVector(1000.f, 0.f, 0.f), FRotator::ZeroRotator, SpawnParameters);
	if (!TestNotNull(TEXT("Player"), Player) || !TestNotNull(TEXT("Bystander"), Bystander) ||
		!TestNotNull(TEXT("Opponent"), Opponent) || !TestNotNull(TEXT("Further opponent"), FurtherOpponent))
	{
		return false;
	}

	TestTrue(TEXT("Starts in exploration"), Player->GetGameplayState() == EArcaneGameplayState::Exploration);
	Player->ToggleCombatMode();
	TestTrue(TEXT("Untagged characters cannot start combat"),
		Player->GetGameplayState() == EArcaneGameplayState::Exploration);
	TestNull(TEXT("No eligible opponent"), Player->GetLockedTarget());

	Opponent->Tags.Add(TEXT("ArcaneOpponent"));
	FurtherOpponent->Tags.Add(TEXT("ArcaneOpponent"));
	Player->ToggleCombatMode();
	TestTrue(TEXT("Switches to combat"), Player->GetGameplayState() == EArcaneGameplayState::Combat);
	TestEqual(TEXT("Locks onto closest eligible opponent"), Player->GetLockedTarget(), Opponent);
	TestEqual(TEXT("Transition stays in the same world"), Player->GetWorld(), World);

	USpringArmComponent* CameraBoom = Player->GetCameraBoom();
	const float ExplorationArm = CameraBoom->TargetArmLength;
	Player->Tick(1.f / 60.f);
	TestTrue(TEXT("Camera arm widens to frame the encounter"), CameraBoom->TargetArmLength > ExplorationArm);
	TestTrue(TEXT("Camera pivot moves toward the target"), CameraBoom->TargetOffset.X > 0.f);

	Player->ToggleCombatMode();
	TestTrue(TEXT("Toggle restores exploration"), Player->GetGameplayState() == EArcaneGameplayState::Exploration);
	TestNull(TEXT("Exiting releases target"), Player->GetLockedTarget());
	for (int32 TickIndex = 0; TickIndex < 120; ++TickIndex)
	{
		Player->Tick(1.f / 60.f);
	}
	TestTrue(TEXT("Camera restores exploration distance"), FMath::IsNearlyEqual(CameraBoom->TargetArmLength, ExplorationArm));
	TestTrue(TEXT("Camera restores exploration pivot"), CameraBoom->TargetOffset.IsNearlyZero());

	Player->ToggleCombatMode();
	Opponent->SetActorLocation(FVector(5000.f, 0.f, 0.f));
	Player->Tick(1.f / 60.f);
	TestTrue(TEXT("Out-of-range target returns player to exploration"),
		Player->GetGameplayState() == EArcaneGameplayState::Exploration);
	TestNull(TEXT("Out-of-range target releases lock"), Player->GetLockedTarget());

	Player->ToggleCombatMode();
	TestEqual(TEXT("After loss, next transition can lock a different target"), Player->GetLockedTarget(), FurtherOpponent);
	FurtherOpponent->Destroy();
	Player->Tick(1.f / 60.f);
	TestTrue(TEXT("Destroyed target returns player to exploration"),
		Player->GetGameplayState() == EArcaneGameplayState::Exploration);
	TestNull(TEXT("Destroyed target releases lock"), Player->GetLockedTarget());
	return true;
}

#endif
