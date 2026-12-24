#include "ArcaneCombatAttributes.h"

#include "AbilitySystemComponent.h"
#include "GameplayEffectExtension.h"

namespace ArcaneCombatTags
{
	UE_DEFINE_GAMEPLAY_TAG(State_InCombat, "Arcane.State.InCombat");
	UE_DEFINE_GAMEPLAY_TAG(State_Defeated, "Arcane.State.Defeated");
	UE_DEFINE_GAMEPLAY_TAG(Damage_Physical, "Arcane.Damage.Physical");
	UE_DEFINE_GAMEPLAY_TAG(Damage_Magical, "Arcane.Damage.Magical");
}

void UArcaneCombatAttributes::PreAttributeBaseChange(const FGameplayAttribute& Attribute, float& NewValue) const
{
	Super::PreAttributeBaseChange(Attribute, NewValue);
	ClampAttribute(Attribute, NewValue);
}

void UArcaneCombatAttributes::PreAttributeChange(const FGameplayAttribute& Attribute, float& NewValue)
{
	Super::PreAttributeChange(Attribute, NewValue);
	ClampAttribute(Attribute, NewValue);
}

void UArcaneCombatAttributes::ClampAttribute(const FGameplayAttribute& Attribute, float& NewValue) const
{
	NewValue = FMath::IsFinite(NewValue) ? FMath::Max(0.f, NewValue) : 0.f;
	if (Attribute == GetHealthAttribute())
	{
		NewValue = FMath::Min(NewValue, GetMaxHealth());
	}
	else if (Attribute == GetManaAttribute())
	{
		NewValue = FMath::Min(NewValue, GetMaxMana());
	}
}

void UArcaneCombatAttributes::PostAttributeChange(const FGameplayAttribute& Attribute, float OldValue, float NewValue)
{
	Super::PostAttributeChange(Attribute, OldValue, NewValue);

	UAbilitySystemComponent* ASC = GetOwningAbilitySystemComponent();
	if (!ASC)
	{
		return;
	}

	if (Attribute == GetMaxHealthAttribute() && GetHealth() > NewValue)
	{
		ASC->SetNumericAttributeBase(GetHealthAttribute(), NewValue);
	}
	else if (Attribute == GetMaxManaAttribute() && GetMana() > NewValue)
	{
		ASC->SetNumericAttributeBase(GetManaAttribute(), NewValue);
	}
	else if (Attribute == GetHealthAttribute() && OldValue > 0.f && NewValue <= 0.f &&
		!ASC->HasMatchingGameplayTag(ArcaneCombatTags::State_Defeated))
	{
		ASC->AddLooseGameplayTag(ArcaneCombatTags::State_Defeated);
		OnDefeated.Broadcast(ASC->GetAvatarActor());
	}
}

void UArcaneCombatAttributes::PostGameplayEffectExecute(const FGameplayEffectModCallbackData& Data)
{
	Super::PostGameplayEffectExecute(Data);
	if (Data.EvaluatedData.Attribute != GetIncomingDamageAttribute())
	{
		return;
	}

	const float Damage = IncomingDamage.GetCurrentValue();
	Data.Target.SetNumericAttributeBase(GetIncomingDamageAttribute(), 0.f);
	if (Damage > 0.f && GetHealth() > 0.f && !Data.Target.HasMatchingGameplayTag(ArcaneCombatTags::State_Defeated))
	{
		Data.Target.SetNumericAttributeBase(GetHealthAttribute(), GetHealth() - Damage);
	}
}
