#include "ArcaneCombatAttributes.h"
#include "ArcaneCombatEffects.h"
#include <limits>

#if WITH_DEV_AUTOMATION_TESTS

#include "AbilitySystemComponent.h"
#include "Engine/Engine.h"
#include "Engine/World.h"
#include "GameFramework/Actor.h"
#include "Misc/AutomationTest.h"
#include "Misc/ScopeExit.h"

namespace
{
	struct FCombatTestActor
	{
		AActor* Actor = nullptr;
		UAbilitySystemComponent* ASC = nullptr;
		UArcaneCombatAttributes* Attributes = nullptr;
	};

	FCombatTestActor SpawnCombatant(UWorld& World)
	{
		FCombatTestActor Result;
		Result.Actor = World.SpawnActor<AActor>();
		if (Result.Actor)
		{
			Result.ASC = NewObject<UAbilitySystemComponent>(Result.Actor);
			Result.Actor->AddInstanceComponent(Result.ASC);
			Result.ASC->RegisterComponent();
			Result.ASC->InitAbilityActorInfo(Result.Actor, Result.Actor);
			Result.Attributes = NewObject<UArcaneCombatAttributes>(Result.Actor);
			Result.ASC->AddAttributeSetSubobject(Result.Attributes);
		}
		return Result;
	}
}

IMPLEMENT_SIMPLE_AUTOMATION_TEST(FArcaneCombatAttributeTest, "ProjectArcane.Prototype.Combat.AttributesAndDamage",
	EAutomationTestFlags::EditorContext | EAutomationTestFlags::ProductFilter)

bool FArcaneCombatAttributeTest::RunTest(const FString& Parameters)
{
	UWorld* World = UWorld::CreateWorld(EWorldType::Game, false);
	if (!TestNotNull(TEXT("Transient world"), World))
	{
		return false;
	}
	GEngine->CreateNewWorldContext(EWorldType::Game).SetCurrentWorld(World);
	ON_SCOPE_EXIT
	{
		World->DestroyWorld(false);
		GEngine->DestroyWorldContext(World);
	};

	const FCombatTestActor Source = SpawnCombatant(*World);
	const FCombatTestActor Target = SpawnCombatant(*World);
	const FCombatTestActor ZeroHealthActor = SpawnCombatant(*World);
	if (!TestNotNull(TEXT("Source attributes"), Source.Attributes) ||
		!TestNotNull(TEXT("Target attributes"), Target.Attributes) ||
		!TestNotNull(TEXT("Zero-health actor attributes"), ZeroHealthActor.Attributes))
	{
		return false;
	}

	TestTrue(TEXT("Default attributes initialized by instant effect"), FArcaneCombatEffects::Initialize(*Source.ASC, {}));
	TestEqual(TEXT("Default health"), Source.Attributes->GetHealth(), 1000.f);
	TestEqual(TEXT("Default max health"), Source.Attributes->GetMaxHealth(), 1000.f);
	TestEqual(TEXT("Default mana"), Source.Attributes->GetMana(), 100.f);
	TestEqual(TEXT("Default max mana"), Source.Attributes->GetMaxMana(), 100.f);
	TestEqual(TEXT("Default physical attack"), Source.Attributes->GetPhysicalAttack(), 100.f);
	TestEqual(TEXT("Default magical attack"), Source.Attributes->GetMagicalAttack(), 100.f);
	TestEqual(TEXT("Default physical defense"), Source.Attributes->GetPhysicalDefense(), 50.f);
	TestEqual(TEXT("Default magical defense"), Source.Attributes->GetMagicalDefense(), 50.f);

	FArcaneCombatAttributeDefaults TargetDefaults;
	TargetDefaults.MaxHealth = 400.f;
	TargetDefaults.MaxMana = 30.f;
	TargetDefaults.PhysicalDefense = 25.f;
	TargetDefaults.MagicalDefense = 100.f;
	TestTrue(TEXT("Custom target attributes initialized"), FArcaneCombatEffects::Initialize(*Target.ASC, TargetDefaults));
	TestEqual(TEXT("Initial health clamped to configured maximum"), Target.Attributes->GetHealth(), 400.f);
	TestEqual(TEXT("Initial mana clamped to configured maximum"), Target.Attributes->GetMana(), 30.f);
	TestEqual(TEXT("Self-damage denied"),
		FArcaneCombatEffects::ApplyDamage(*Source.ASC, *Source.ASC, EArcaneDamageType::Physical, 1.f), 0.f);
	TestEqual(TEXT("Negative power denied"),
		FArcaneCombatEffects::ApplyDamage(*Source.ASC, *Target.ASC, EArcaneDamageType::Physical, -1.f), 0.f);
	TestEqual(TEXT("Zero power denied"),
		FArcaneCombatEffects::ApplyDamage(*Source.ASC, *Target.ASC, EArcaneDamageType::Physical, 0.f), 0.f);
	TestEqual(TEXT("Non-finite power denied"), FArcaneCombatEffects::ApplyDamage(*Source.ASC, *Target.ASC,
		EArcaneDamageType::Physical, std::numeric_limits<float>::infinity()), 0.f);

	Source.ASC->SetNumericAttributeBase(UArcaneCombatAttributes::GetPhysicalAttackAttribute(), 200.f);
	Source.ASC->SetNumericAttributeBase(UArcaneCombatAttributes::GetMagicalAttackAttribute(), 80.f);
	const float PhysicalDamage = FArcaneCombatEffects::ApplyDamage(*Source.ASC, *Target.ASC, EArcaneDamageType::Physical, 1.f);
	TestEqual(TEXT("Physical effect uses physical attack and defense"), PhysicalDamage, 160.f);
	const float MagicalDamage = FArcaneCombatEffects::ApplyDamage(*Source.ASC, *Target.ASC, EArcaneDamageType::Magical, 1.f);
	TestEqual(TEXT("Magical effect uses magical attack and defense"), MagicalDamage, 40.f);
	TestEqual(TEXT("Both effects update only the target"), Target.Attributes->GetHealth(), 200.f);
	TestEqual(TEXT("Source health remains unchanged"), Source.Attributes->GetHealth(), 1000.f);

	Target.ASC->SetNumericAttributeBase(UArcaneCombatAttributes::GetMaxHealthAttribute(), 90.f);
	Target.ASC->SetNumericAttributeBase(UArcaneCombatAttributes::GetMaxManaAttribute(), 12.f);
	TestEqual(TEXT("Lowered maximum clamps current health"), Target.Attributes->GetHealth(), 90.f);
	TestEqual(TEXT("Lowered maximum clamps current mana"), Target.Attributes->GetMana(), 12.f);
	Target.ASC->SetNumericAttributeBase(UArcaneCombatAttributes::GetManaAttribute(), -9.f);
	TestEqual(TEXT("Mana minimum enforced"), Target.Attributes->GetMana(), 0.f);
	Target.ASC->SetNumericAttributeBase(UArcaneCombatAttributes::GetManaAttribute(), 125.f);
	TestEqual(TEXT("Mana maximum enforced on later writes"), Target.Attributes->GetMana(), 12.f);
	Target.ASC->SetNumericAttributeBase(UArcaneCombatAttributes::GetHealthAttribute(), 950.f);
	TestEqual(TEXT("Health maximum enforced on later writes"), Target.Attributes->GetHealth(), 90.f);

	int32 DefeatCount = 0;
	AActor* LastDefeated = nullptr;
	float LastHealth = -1.f;
	const FDelegateHandle DefeatedHandle = Target.Attributes->OnDefeated.AddLambda([&](AActor* DefeatedActor)
	{
		++DefeatCount;
		LastDefeated = DefeatedActor;
	});
	auto& HealthDelegate = Target.ASC->GetGameplayAttributeValueChangeDelegate(UArcaneCombatAttributes::GetHealthAttribute());
	const FDelegateHandle HealthHandle = HealthDelegate.AddLambda([&](const FOnAttributeChangeData& Change)
	{
		LastHealth = Change.NewValue;
	});

	const float LethalDamage = FArcaneCombatEffects::ApplyDamage(*Source.ASC, *Target.ASC, EArcaneDamageType::Physical, 10.f);
	TestEqual(TEXT("Overkill reports only actual health removed"), LethalDamage, 90.f);
	TestEqual(TEXT("Health minimum enforced"), Target.Attributes->GetHealth(), 0.f);
	TestEqual(TEXT("GAS attribute change notification reports zero"), LastHealth, 0.f);
	TestEqual(TEXT("Defeat event identifies the target"), LastDefeated, Target.Actor);
	TestTrue(TEXT("Defeated actor receives state tag"), Target.ASC->HasMatchingGameplayTag(ArcaneCombatTags::State_Defeated));
	TestEqual(TEXT("Defeated actor cannot take another hit"),
		FArcaneCombatEffects::ApplyDamage(*Source.ASC, *Target.ASC, EArcaneDamageType::Magical, 1.f), 0.f);
	TestEqual(TEXT("Defeated actor cannot hit the source"),
		FArcaneCombatEffects::ApplyDamage(*Target.ASC, *Source.ASC, EArcaneDamageType::Magical, 1.f), 0.f);
	TestEqual(TEXT("Defeat broadcasts once"), DefeatCount, 1);
	Target.Attributes->OnDefeated.Remove(DefeatedHandle);
	HealthDelegate.Remove(HealthHandle);

	FArcaneCombatAttributeDefaults ZeroHealthDefaults;
	ZeroHealthDefaults.Health = 0.f;
	int32 InitialDefeatCount = 0;
	const FDelegateHandle ZeroHandle = ZeroHealthActor.Attributes->OnDefeated.AddLambda([&](AActor*) { ++InitialDefeatCount; });
	TestTrue(TEXT("Zero-health actor can initialize"),
		FArcaneCombatEffects::Initialize(*ZeroHealthActor.ASC, ZeroHealthDefaults));
	TestTrue(TEXT("Zero-health actor initializes defeated"),
		ZeroHealthActor.ASC->HasMatchingGameplayTag(ArcaneCombatTags::State_Defeated));
	TestEqual(TEXT("Initialization at zero does not broadcast a transition"), InitialDefeatCount, 0);
	ZeroHealthActor.Attributes->OnDefeated.Remove(ZeroHandle);
	return true;
}

#endif
