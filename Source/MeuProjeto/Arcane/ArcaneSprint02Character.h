#pragma once

#include "AbilitySystemInterface.h"
#include "ArcaneCombatAttributes.h"
#include "ArcanePrototypeCharacter.h"
#include "ArcaneStrikeComponent.h"
#include "ArcaneSprint02Character.generated.h"

struct FOnAttributeChangeData;

DECLARE_DYNAMIC_MULTICAST_DELEGATE_ThreeParams(FArcaneAttributeChanged, FGameplayAttribute, Attribute,
	float, OldValue, float, NewValue);
DECLARE_DYNAMIC_MULTICAST_DELEGATE_OneParam(FArcanePrototypeDefeated, AActor*, Combatant);

UCLASS(Blueprintable)
class MEUPROJETO_API AArcaneSprint02Character : public AArcanePrototypeCharacter, public IAbilitySystemInterface
{
	GENERATED_BODY()

public:
	AArcaneSprint02Character();
	virtual UAbilitySystemComponent* GetAbilitySystemComponent() const override;
	virtual void UnPossessed() override;

	UFUNCTION(BlueprintPure, Category="Arcane|Attributes")
	const UArcaneCombatAttributes* GetCombatAttributes() const { return Attributes; }

	UPROPERTY(BlueprintAssignable, Category="Arcane|Attributes")
	FArcaneAttributeChanged OnCombatAttributeChanged;

	UPROPERTY(BlueprintAssignable, Category="Arcane|Attributes")
	FArcanePrototypeDefeated OnPrototypeDefeated;

protected:
	virtual void BeginPlay() override;
	virtual void EndPlay(const EEndPlayReason::Type EndPlayReason) override;
	virtual void SetupPlayerInputComponent(UInputComponent* PlayerInputComponent) override;

	UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category="Arcane|Attributes")
	TObjectPtr<UAbilitySystemComponent> AbilitySystem;

	UPROPERTY(VisibleAnywhere, Category="Arcane|Attributes")
	TObjectPtr<UArcaneCombatAttributes> Attributes;

	UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category="Arcane|Strike")
	TObjectPtr<UArcaneStrikeComponent> StrikeDetector;

	UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category="Arcane|Strike")
	TObjectPtr<UArcaneHurtboxComponent> Hurtbox;

	UPROPERTY(EditDefaultsOnly, Category="Arcane|Attributes")
	FArcaneCombatAttributeDefaults AttributeDefaults;

	UPROPERTY(EditDefaultsOnly, Category="Arcane|Strike")
	FArcaneStrikeDefinition PrototypeStrike;

	UPROPERTY(EditDefaultsOnly, Category="Arcane|Strike", meta=(ClampMin="1"))
	float DefenseScale = 100.f;

	UPROPERTY(EditDefaultsOnly, Category="Arcane|Debug")
	bool bShowPrototypeFeedback = true;

	UPROPERTY(EditDefaultsOnly, Category="Arcane|Input")
	TObjectPtr<UInputAction> PhysicalStrikeAction;

	UPROPERTY(EditDefaultsOnly, Category="Arcane|Input")
	TObjectPtr<UInputAction> MagicalStrikeAction;

	UPROPERTY(EditDefaultsOnly, Category="Arcane|Input")
	TObjectPtr<UInputMappingContext> StrikeMappingContext;

private:
	void StartPhysicalStrike();
	void StartMagicalStrike();
	void StartPrototypeStrike(EArcaneDamageType Type);
	void ResolveStrikeContact(AActor* Target, const FArcaneStrikeDefinition& Definition, FGuid ExecutionId);
	void HandleStrikeEnded(FGuid ExecutionId, int32 ContactCount);
	void HandleAttributeChanged(const FOnAttributeChangeData& Data, FGameplayAttribute Attribute);
	void HandleDefeated(AActor* DefeatedActor);
	void RemoveStrikeMapping();
	void Report(const FString& Message) const;
	FString FormatVitals() const;

	UFUNCTION()
	void HandleGameplayStateChanged(EArcaneGameplayState State, ACharacter* Target);

	TWeakObjectPtr<UEnhancedInputLocalPlayerSubsystem> StrikeMappingSubsystem;
};
