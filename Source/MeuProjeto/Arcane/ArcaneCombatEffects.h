#pragma once

#include "CoreMinimal.h"
#include "GameplayEffect.h"
#include "GameplayEffectExecutionCalculation.h"
#include "ArcaneCombatEffects.generated.h"

struct FArcaneCombatAttributeDefaults;
class UAbilitySystemComponent;

UENUM(BlueprintType)
enum class EArcaneDamageType : uint8
{
	Physical,
	Magical
};

struct MEUPROJETO_API FArcaneCombatEffects
{
	static bool Initialize(UAbilitySystemComponent& TargetASC, const FArcaneCombatAttributeDefaults& Defaults);
	static float ApplyDamage(UAbilitySystemComponent& SourceASC, UAbilitySystemComponent& TargetASC,
		EArcaneDamageType Type, float Power, float DefenseScale = 100.f);
};

UCLASS()
class UArcaneInitializeAttributesEffect : public UGameplayEffect
{
	GENERATED_BODY()

public:
	UArcaneInitializeAttributesEffect();
};

UCLASS()
class UArcaneCombatDamageEffect : public UGameplayEffect
{
	GENERATED_BODY()

public:
	UArcaneCombatDamageEffect();
};

UCLASS()
class UArcaneDamageExecution : public UGameplayEffectExecutionCalculation
{
	GENERATED_BODY()

public:
	UArcaneDamageExecution();
	virtual void Execute_Implementation(const FGameplayEffectCustomExecutionParameters& Parameters,
		FGameplayEffectCustomExecutionOutput& Output) const override;

private:
	FGameplayEffectAttributeCaptureDefinition PhysicalAttackCapture;
	FGameplayEffectAttributeCaptureDefinition PhysicalDefenseCapture;
	FGameplayEffectAttributeCaptureDefinition MagicalAttackCapture;
	FGameplayEffectAttributeCaptureDefinition MagicalDefenseCapture;
};
