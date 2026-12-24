#pragma once

#include "AttributeSet.h"
#include "NativeGameplayTags.h"
#include "ArcaneCombatAttributes.generated.h"

namespace ArcaneCombatTags
{
	UE_DECLARE_GAMEPLAY_TAG_EXTERN(State_InCombat);
	UE_DECLARE_GAMEPLAY_TAG_EXTERN(State_Defeated);
	UE_DECLARE_GAMEPLAY_TAG_EXTERN(Damage_Physical);
	UE_DECLARE_GAMEPLAY_TAG_EXTERN(Damage_Magical);
}

USTRUCT(BlueprintType)
struct MEUPROJETO_API FArcaneCombatAttributeDefaults
{
	GENERATED_BODY()

	UPROPERTY(EditAnywhere, BlueprintReadOnly, Category="Arcane|Attributes", meta=(ClampMin="0"))
	float Health = 1000.f;

	UPROPERTY(EditAnywhere, BlueprintReadOnly, Category="Arcane|Attributes", meta=(ClampMin="0"))
	float MaxHealth = 1000.f;

	UPROPERTY(EditAnywhere, BlueprintReadOnly, Category="Arcane|Attributes", meta=(ClampMin="0"))
	float Mana = 100.f;

	UPROPERTY(EditAnywhere, BlueprintReadOnly, Category="Arcane|Attributes", meta=(ClampMin="0"))
	float MaxMana = 100.f;

	UPROPERTY(EditAnywhere, BlueprintReadOnly, Category="Arcane|Attributes", meta=(ClampMin="0"))
	float PhysicalAttack = 100.f;

	UPROPERTY(EditAnywhere, BlueprintReadOnly, Category="Arcane|Attributes", meta=(ClampMin="0"))
	float MagicalAttack = 100.f;

	UPROPERTY(EditAnywhere, BlueprintReadOnly, Category="Arcane|Attributes", meta=(ClampMin="0"))
	float PhysicalDefense = 50.f;

	UPROPERTY(EditAnywhere, BlueprintReadOnly, Category="Arcane|Attributes", meta=(ClampMin="0"))
	float MagicalDefense = 50.f;
};

DECLARE_MULTICAST_DELEGATE_OneParam(FArcaneCombatDefeated, AActor*);

UCLASS(BlueprintType)
class MEUPROJETO_API UArcaneCombatAttributes : public UAttributeSet
{
	GENERATED_BODY()

public:
	GAMEPLAYATTRIBUTE_PROPERTY_GETTER(UArcaneCombatAttributes, Health)
	GAMEPLAYATTRIBUTE_VALUE_GETTER(Health)
	GAMEPLAYATTRIBUTE_PROPERTY_GETTER(UArcaneCombatAttributes, MaxHealth)
	GAMEPLAYATTRIBUTE_VALUE_GETTER(MaxHealth)
	GAMEPLAYATTRIBUTE_PROPERTY_GETTER(UArcaneCombatAttributes, Mana)
	GAMEPLAYATTRIBUTE_VALUE_GETTER(Mana)
	GAMEPLAYATTRIBUTE_PROPERTY_GETTER(UArcaneCombatAttributes, MaxMana)
	GAMEPLAYATTRIBUTE_VALUE_GETTER(MaxMana)
	GAMEPLAYATTRIBUTE_PROPERTY_GETTER(UArcaneCombatAttributes, PhysicalAttack)
	GAMEPLAYATTRIBUTE_VALUE_GETTER(PhysicalAttack)
	GAMEPLAYATTRIBUTE_PROPERTY_GETTER(UArcaneCombatAttributes, MagicalAttack)
	GAMEPLAYATTRIBUTE_VALUE_GETTER(MagicalAttack)
	GAMEPLAYATTRIBUTE_PROPERTY_GETTER(UArcaneCombatAttributes, PhysicalDefense)
	GAMEPLAYATTRIBUTE_VALUE_GETTER(PhysicalDefense)
	GAMEPLAYATTRIBUTE_PROPERTY_GETTER(UArcaneCombatAttributes, MagicalDefense)
	GAMEPLAYATTRIBUTE_VALUE_GETTER(MagicalDefense)
	GAMEPLAYATTRIBUTE_PROPERTY_GETTER(UArcaneCombatAttributes, IncomingDamage)

	FArcaneCombatDefeated OnDefeated;

	virtual void PreAttributeBaseChange(const FGameplayAttribute& Attribute, float& NewValue) const override;
	virtual void PreAttributeChange(const FGameplayAttribute& Attribute, float& NewValue) override;
	virtual void PostAttributeChange(const FGameplayAttribute& Attribute, float OldValue, float NewValue) override;
	virtual void PostGameplayEffectExecute(const FGameplayEffectModCallbackData& Data) override;

private:
	void ClampAttribute(const FGameplayAttribute& Attribute, float& NewValue) const;

	UPROPERTY(BlueprintReadOnly, Category="Arcane|Attributes", meta=(AllowPrivateAccess="true"))
	FGameplayAttributeData Health;

	UPROPERTY(BlueprintReadOnly, Category="Arcane|Attributes", meta=(AllowPrivateAccess="true"))
	FGameplayAttributeData MaxHealth;

	UPROPERTY(BlueprintReadOnly, Category="Arcane|Attributes", meta=(AllowPrivateAccess="true"))
	FGameplayAttributeData Mana;

	UPROPERTY(BlueprintReadOnly, Category="Arcane|Attributes", meta=(AllowPrivateAccess="true"))
	FGameplayAttributeData MaxMana;

	UPROPERTY(BlueprintReadOnly, Category="Arcane|Attributes", meta=(AllowPrivateAccess="true"))
	FGameplayAttributeData PhysicalAttack;

	UPROPERTY(BlueprintReadOnly, Category="Arcane|Attributes", meta=(AllowPrivateAccess="true"))
	FGameplayAttributeData MagicalAttack;

	UPROPERTY(BlueprintReadOnly, Category="Arcane|Attributes", meta=(AllowPrivateAccess="true"))
	FGameplayAttributeData PhysicalDefense;

	UPROPERTY(BlueprintReadOnly, Category="Arcane|Attributes", meta=(AllowPrivateAccess="true"))
	FGameplayAttributeData MagicalDefense;

	UPROPERTY()
	FGameplayAttributeData IncomingDamage;
};
