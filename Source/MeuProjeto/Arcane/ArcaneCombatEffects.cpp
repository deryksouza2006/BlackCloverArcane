#include "ArcaneCombatEffects.h"

#include "AbilitySystemComponent.h"
#include "ArcaneCombatAttributes.h"

namespace
{
	UE_DEFINE_GAMEPLAY_TAG_STATIC(Data_MaxHealth, "Arcane.Data.MaxHealth");
	UE_DEFINE_GAMEPLAY_TAG_STATIC(Data_MaxMana, "Arcane.Data.MaxMana");
	UE_DEFINE_GAMEPLAY_TAG_STATIC(Data_Health, "Arcane.Data.Health");
	UE_DEFINE_GAMEPLAY_TAG_STATIC(Data_Mana, "Arcane.Data.Mana");
	UE_DEFINE_GAMEPLAY_TAG_STATIC(Data_PhysicalAttack, "Arcane.Data.PhysicalAttack");
	UE_DEFINE_GAMEPLAY_TAG_STATIC(Data_MagicalAttack, "Arcane.Data.MagicalAttack");
	UE_DEFINE_GAMEPLAY_TAG_STATIC(Data_PhysicalDefense, "Arcane.Data.PhysicalDefense");
	UE_DEFINE_GAMEPLAY_TAG_STATIC(Data_MagicalDefense, "Arcane.Data.MagicalDefense");
	UE_DEFINE_GAMEPLAY_TAG_STATIC(Data_DamagePower, "Arcane.Data.DamagePower");
	UE_DEFINE_GAMEPLAY_TAG_STATIC(Data_DefenseScale, "Arcane.Data.DefenseScale");

	struct FInitializationModifier
	{
		FGameplayAttribute (*GetAttribute)();
		const FNativeGameplayTag& DataTag;
		float FArcaneCombatAttributeDefaults::* DefaultValue;
	};

	// GAS executes these overrides in order. Resource maxima must precede the resources they bound.
	const FInitializationModifier InitialModifiers[] =
	{
		{ &UArcaneCombatAttributes::GetMaxHealthAttribute, Data_MaxHealth, &FArcaneCombatAttributeDefaults::MaxHealth },
		{ &UArcaneCombatAttributes::GetMaxManaAttribute, Data_MaxMana, &FArcaneCombatAttributeDefaults::MaxMana },
		{ &UArcaneCombatAttributes::GetHealthAttribute, Data_Health, &FArcaneCombatAttributeDefaults::Health },
		{ &UArcaneCombatAttributes::GetManaAttribute, Data_Mana, &FArcaneCombatAttributeDefaults::Mana },
		{ &UArcaneCombatAttributes::GetPhysicalAttackAttribute, Data_PhysicalAttack, &FArcaneCombatAttributeDefaults::PhysicalAttack },
		{ &UArcaneCombatAttributes::GetMagicalAttackAttribute, Data_MagicalAttack, &FArcaneCombatAttributeDefaults::MagicalAttack },
		{ &UArcaneCombatAttributes::GetPhysicalDefenseAttribute, Data_PhysicalDefense, &FArcaneCombatAttributeDefaults::PhysicalDefense },
		{ &UArcaneCombatAttributes::GetMagicalDefenseAttribute, Data_MagicalDefense, &FArcaneCombatAttributeDefaults::MagicalDefense }
	};
}

UArcaneInitializeAttributesEffect::UArcaneInitializeAttributesEffect()
{
	DurationPolicy = EGameplayEffectDurationType::Instant;
	for (const FInitializationModifier& Initial : InitialModifiers)
	{
		FGameplayModifierInfo& Modifier = Modifiers.AddDefaulted_GetRef();
		Modifier.Attribute = Initial.GetAttribute();
		Modifier.ModifierOp = EGameplayModOp::Override;
		FSetByCallerFloat Magnitude;
		Magnitude.DataTag = Initial.DataTag;
		Modifier.ModifierMagnitude = FGameplayEffectModifierMagnitude(Magnitude);
	}
}

UArcaneCombatDamageEffect::UArcaneCombatDamageEffect()
{
	DurationPolicy = EGameplayEffectDurationType::Instant;
	Executions.AddDefaulted_GetRef().CalculationClass = UArcaneDamageExecution::StaticClass();
}

UArcaneDamageExecution::UArcaneDamageExecution()
	: PhysicalAttackCapture(UArcaneCombatAttributes::GetPhysicalAttackAttribute(), EGameplayEffectAttributeCaptureSource::Source, false)
	, PhysicalDefenseCapture(UArcaneCombatAttributes::GetPhysicalDefenseAttribute(), EGameplayEffectAttributeCaptureSource::Target, false)
	, MagicalAttackCapture(UArcaneCombatAttributes::GetMagicalAttackAttribute(), EGameplayEffectAttributeCaptureSource::Source, false)
	, MagicalDefenseCapture(UArcaneCombatAttributes::GetMagicalDefenseAttribute(), EGameplayEffectAttributeCaptureSource::Target, false)
{
	RelevantAttributesToCapture = { PhysicalAttackCapture, PhysicalDefenseCapture, MagicalAttackCapture, MagicalDefenseCapture };
}

void UArcaneDamageExecution::Execute_Implementation(const FGameplayEffectCustomExecutionParameters& Parameters,
	FGameplayEffectCustomExecutionOutput& Output) const
{
	const FGameplayEffectSpec& Spec = Parameters.GetOwningSpec();
	FGameplayTagContainer AssetTags;
	Spec.GetAllAssetTags(AssetTags);
	const bool bPhysical = AssetTags.HasTagExact(ArcaneCombatTags::Damage_Physical);
	const bool bMagical = AssetTags.HasTagExact(ArcaneCombatTags::Damage_Magical);
	if (bPhysical == bMagical)
	{
		return;
	}

	const float Power = Spec.GetSetByCallerMagnitude(Data_DamagePower, false);
	const float DefenseScale = Spec.GetSetByCallerMagnitude(Data_DefenseScale, false);
	if (!FMath::IsFinite(Power) || Power <= 0.f || !FMath::IsFinite(DefenseScale) || DefenseScale <= 0.f)
	{
		return;
	}

	FAggregatorEvaluateParameters Evaluation;
	Evaluation.SourceTags = Spec.CapturedSourceTags.GetAggregatedTags();
	Evaluation.TargetTags = Spec.CapturedTargetTags.GetAggregatedTags();
	float Attack = 0.f;
	float Defense = 0.f;
	if (!Parameters.AttemptCalculateCapturedAttributeMagnitude(bPhysical ? PhysicalAttackCapture : MagicalAttackCapture,
		Evaluation, Attack) ||
		!Parameters.AttemptCalculateCapturedAttributeMagnitude(bPhysical ? PhysicalDefenseCapture : MagicalDefenseCapture,
			Evaluation, Defense) || !FMath::IsFinite(Attack) || !FMath::IsFinite(Defense))
	{
		return;
	}

	const double Mitigation = static_cast<double>(DefenseScale) / (static_cast<double>(DefenseScale) + FMath::Max(0.f, Defense));
	const double Damage = static_cast<double>(Power) * FMath::Max(0.f, Attack) * Mitigation;
	if (Damage > 0.0)
	{
		Output.AddOutputModifier(FGameplayModifierEvaluatedData(UArcaneCombatAttributes::GetIncomingDamageAttribute(),
			EGameplayModOp::AddBase, static_cast<float>(FMath::Min(Damage, static_cast<double>(TNumericLimits<float>::Max())))));
	}
}

bool FArcaneCombatEffects::Initialize(UAbilitySystemComponent& TargetASC, const FArcaneCombatAttributeDefaults& Defaults)
{
	const UArcaneCombatAttributes* Attributes = TargetASC.GetSet<UArcaneCombatAttributes>();
	if (!Attributes || TargetASC.HasMatchingGameplayTag(ArcaneCombatTags::State_Defeated))
	{
		return false;
	}

	FGameplayEffectSpecHandle Spec = TargetASC.MakeOutgoingSpec(UArcaneInitializeAttributesEffect::StaticClass(), 1.f,
		TargetASC.MakeEffectContext());
	if (!Spec.IsValid())
	{
		return false;
	}

	for (const FInitializationModifier& Initial : InitialModifiers)
	{
		const float Value = Defaults.*Initial.DefaultValue;
		Spec.Data->SetSetByCallerMagnitude(Initial.DataTag, FMath::IsFinite(Value) ? FMath::Max(Value, 0.f) : 0.f);
	}
	const bool bApplied = TargetASC.ApplyGameplayEffectSpecToSelf(*Spec.Data.Get()).WasSuccessfullyApplied();
	if (bApplied && Attributes->GetHealth() <= 0.f)
	{
		// An actor configured at zero starts defeated. No live-to-defeated transition occurred.
		TargetASC.SetLooseGameplayTagCount(ArcaneCombatTags::State_Defeated, 1);
	}
	return bApplied;
}

float FArcaneCombatEffects::ApplyDamage(UAbilitySystemComponent& SourceASC, UAbilitySystemComponent& TargetASC,
	EArcaneDamageType Type, float Power, float DefenseScale)
{
	const UArcaneCombatAttributes* SourceAttributes = SourceASC.GetSet<UArcaneCombatAttributes>();
	const UArcaneCombatAttributes* TargetAttributes = TargetASC.GetSet<UArcaneCombatAttributes>();
	if (&SourceASC == &TargetASC || !SourceAttributes || SourceAttributes->GetHealth() <= 0.f ||
		!TargetAttributes || TargetAttributes->GetHealth() <= 0.f ||
		SourceASC.HasMatchingGameplayTag(ArcaneCombatTags::State_Defeated) ||
		TargetASC.HasMatchingGameplayTag(ArcaneCombatTags::State_Defeated) ||
		!FMath::IsFinite(Power) || Power <= 0.f || !FMath::IsFinite(DefenseScale) || DefenseScale <= 0.f)
	{
		return 0.f;
	}

	FGameplayEffectSpecHandle Spec = SourceASC.MakeOutgoingSpec(UArcaneCombatDamageEffect::StaticClass(), 1.f,
		SourceASC.MakeEffectContext());
	if (!Spec.IsValid())
	{
		return 0.f;
	}

	switch (Type)
	{
	case EArcaneDamageType::Physical:
		Spec.Data->AddDynamicAssetTag(ArcaneCombatTags::Damage_Physical);
		break;
	case EArcaneDamageType::Magical:
		Spec.Data->AddDynamicAssetTag(ArcaneCombatTags::Damage_Magical);
		break;
	default:
		return 0.f;
	}

	Spec.Data->SetSetByCallerMagnitude(Data_DamagePower, Power);
	Spec.Data->SetSetByCallerMagnitude(Data_DefenseScale, DefenseScale);
	const float PreviousHealth = TargetAttributes->GetHealth();
	SourceASC.ApplyGameplayEffectSpecToTarget(*Spec.Data.Get(), &TargetASC);
	return FMath::Max(0.f, PreviousHealth - TargetAttributes->GetHealth());
}
