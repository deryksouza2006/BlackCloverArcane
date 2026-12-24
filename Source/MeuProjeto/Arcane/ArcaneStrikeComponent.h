#pragma once

#include "Components/ActorComponent.h"
#include "Components/BoxComponent.h"
#include "TimerManager.h"
#include "ArcaneCombatEffects.h"
#include "ArcaneStrikeComponent.generated.h"

USTRUCT(BlueprintType)
struct FArcaneStrikeDefinition
{
	GENERATED_BODY()

	UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Strike")
	FVector OriginOffset = FVector::ZeroVector;

	UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Strike")
	FRotator RotationOffset = FRotator::ZeroRotator;

	UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Strike", meta=(ClampMin="1", Units="cm"))
	float Reach = 185.f;

	UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Strike", meta=(ClampMin="1", Units="cm"))
	float HalfWidth = 45.f;

	UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Strike", meta=(ClampMin="1", Units="cm"))
	float HalfHeight = 65.f;

	UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Strike", meta=(ClampMin="0.01", Units="s"))
	float ActiveSeconds = 0.12f;

	UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Strike")
	EArcaneDamageType DamageType = EArcaneDamageType::Physical;

	UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Strike", meta=(ClampMin="0"))
	float Power = 1.f;

	// None accepts any eligible hurtbox. An optional actor tag can restrict a particular move.
	UPROPERTY(EditAnywhere, BlueprintReadWrite, Category="Strike")
	FName RequiredTargetTag;
};

UCLASS(ClassGroup=(Arcane), meta=(BlueprintSpawnableComponent))
class MEUPROJETO_API UArcaneHurtboxComponent : public UBoxComponent
{
	GENERATED_BODY()

public:
	UArcaneHurtboxComponent();
};

DECLARE_MULTICAST_DELEGATE_ThreeParams(FArcaneStrikeContact, AActor*, const FArcaneStrikeDefinition&, FGuid);
DECLARE_MULTICAST_DELEGATE_TwoParams(FArcaneStrikeEnded, FGuid, int32);

UCLASS(ClassGroup=(Arcane), meta=(BlueprintSpawnableComponent))
class MEUPROJETO_API UArcaneStrikeComponent : public UActorComponent
{
	GENERATED_BODY()

public:
	FArcaneStrikeContact OnContact;
	FArcaneStrikeEnded OnWindowEnded;

	UFUNCTION(BlueprintCallable, Category="Arcane|Strike")
	FGuid OpenStrike(const FArcaneStrikeDefinition& Definition);

	UFUNCTION(BlueprintCallable, Category="Arcane|Strike")
	void CloseStrike();

	// The timer samples the current shape. Explicit sampling also supports scripted attacks and tests.
	void SampleStrike();

protected:
	virtual void EndPlay(const EEndPlayReason::Type EndPlayReason) override;

	UPROPERTY(EditAnywhere, Category="Arcane|Debug")
	bool bDrawStrikeDebug = false;

private:
	FArcaneStrikeDefinition ActiveStrike;
	FGuid ExecutionId;
	double EndTime = 0.0;
	FTimerHandle SampleTimer;
	TSet<TWeakObjectPtr<AActor>> RegisteredTargets;
};
