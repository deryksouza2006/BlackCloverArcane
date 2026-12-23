#pragma once

#include "MeuProjetoCharacter.h"
#include "ArcanePrototypeCharacter.generated.h"

class UEnhancedInputLocalPlayerSubsystem;
class UInputMappingContext;

UENUM(BlueprintType)
enum class EArcaneGameplayState : uint8
{
	Exploration,
	Combat
};

DECLARE_DYNAMIC_MULTICAST_DELEGATE_TwoParams(FArcaneGameplayStateChanged, EArcaneGameplayState, NewState,
	ACharacter*, LockedTarget);

UCLASS(Blueprintable)
class MEUPROJETO_API AArcanePrototypeCharacter : public AMeuProjetoCharacter
{
	GENERATED_BODY()

public:
	AArcanePrototypeCharacter();

	UFUNCTION(BlueprintCallable, Category="Arcane|Encounter")
	void ToggleCombatMode();

	UFUNCTION(BlueprintPure, Category="Arcane|Encounter")
	EArcaneGameplayState GetGameplayState() const { return GameplayState; }

	UFUNCTION(BlueprintPure, Category="Arcane|Encounter")
	ACharacter* GetLockedTarget() const;

	UPROPERTY(BlueprintAssignable, Category="Arcane|Encounter")
	FArcaneGameplayStateChanged OnGameplayStateChanged;

	virtual void DoMove(float Right, float Forward) override;
	virtual void DoLook(float Yaw, float Pitch) override;
	virtual void Tick(float DeltaSeconds) override;
	virtual void UnPossessed() override;

protected:
	virtual void BeginPlay() override;
	virtual void EndPlay(const EEndPlayReason::Type EndPlayReason) override;
	virtual void SetupPlayerInputComponent(UInputComponent* PlayerInputComponent) override;

	UPROPERTY(EditDefaultsOnly, Category="Arcane|Input")
	TObjectPtr<UInputAction> ToggleCombatAction;

	UPROPERTY(EditDefaultsOnly, Category="Arcane|Input")
	TObjectPtr<UInputMappingContext> CombatMappingContext;

	UPROPERTY(EditDefaultsOnly, Category="Arcane|Targeting")
	FName OpponentTag = TEXT("ArcaneOpponent");

	UPROPERTY(EditDefaultsOnly, Category="Arcane|Targeting", meta=(ClampMin="1"))
	float MaximumLockDistance = 2200.f;

	UPROPERTY(EditDefaultsOnly, Category="Arcane|Movement", meta=(ClampMin="1"))
	float CombatWalkSpeed = 480.f;

	UPROPERTY(EditDefaultsOnly, Category="Arcane|Movement", meta=(ClampMin="1"))
	float CombatTurnRate = 720.f;

	UPROPERTY(EditDefaultsOnly, Category="Arcane|Camera", meta=(ClampMin="1"))
	float MinimumCombatCameraDistance = 460.f;

	UPROPERTY(EditDefaultsOnly, Category="Arcane|Camera", meta=(ClampMin="1"))
	float MaximumCombatCameraDistance = 1600.f;

	UPROPERTY(EditDefaultsOnly, Category="Arcane|Camera", meta=(ClampMin="0"))
	float CombatDistancePerUnitSeparation = 0.65f;

	UPROPERTY(EditDefaultsOnly, Category="Arcane|Camera", meta=(ClampMin="0", ClampMax="1"))
	float CombatFocusWeight = 0.5f;

	UPROPERTY(EditDefaultsOnly, Category="Arcane|Camera", meta=(ClampMin="0"))
	float CombatFocusHeight = 38.f;

	UPROPERTY(EditDefaultsOnly, Category="Arcane|Camera", meta=(ClampMin="-75", ClampMax="-5"))
	float CombatCameraPitch = -17.f;

	UPROPERTY(EditDefaultsOnly, Category="Arcane|Camera", meta=(ClampMin="-60", ClampMax="60"))
	float CombatCameraYawOffset = 32.f;

	UPROPERTY(EditDefaultsOnly, Category="Arcane|Camera", meta=(ClampMin="1"))
	float CameraInterpolationSpeed = 7.f;

private:
	ACharacter* FindOpponent() const;
	bool IsValidOpponent(const ACharacter* Candidate) const;
	void ExitCombat();
	void UpdateCombatView(const ACharacter& Target, float DeltaSeconds);
	void UpdateCameraBoom(const FVector& DesiredOffset, float DesiredLength, float DeltaSeconds, const AActor* Target);
	void RemoveCombatMapping();

	EArcaneGameplayState GameplayState = EArcaneGameplayState::Exploration;
	TWeakObjectPtr<ACharacter> LockedTarget;
	TWeakObjectPtr<UEnhancedInputLocalPlayerSubsystem> MappingSubsystem;
	FVector ExplorationCameraOffset = FVector::ZeroVector;
	float ExplorationCameraDistance = 400.f;
	float ExplorationWalkSpeed = 500.f;
	bool bExplorationOrientsToMovement = true;
};
