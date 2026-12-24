#include "ArcaneSprint02Character.h"

#include "AbilitySystemComponent.h"
#include "ArcaneCombatEffects.h"
#include "EnhancedInputComponent.h"
#include "EnhancedInputSubsystems.h"
#include "Engine/Engine.h"
#include "Engine/LocalPlayer.h"
#include "GameFramework/PlayerController.h"
#include "InputAction.h"
#include "InputMappingContext.h"

DEFINE_LOG_CATEGORY_STATIC(LogArcanePrototype, Log, All);

AArcaneSprint02Character::AArcaneSprint02Character()
{
	AbilitySystem = CreateDefaultSubobject<UAbilitySystemComponent>(TEXT("ArcaneAbilitySystem"));
	Attributes = CreateDefaultSubobject<UArcaneCombatAttributes>(TEXT("ArcaneCombatAttributes"));
	StrikeDetector = CreateDefaultSubobject<UArcaneStrikeComponent>(TEXT("ArcaneStrikeDetector"));
	Hurtbox = CreateDefaultSubobject<UArcaneHurtboxComponent>(TEXT("ArcaneHurtbox"));
	Hurtbox->SetupAttachment(GetRootComponent());
}

UAbilitySystemComponent* AArcaneSprint02Character::GetAbilitySystemComponent() const
{
	return AbilitySystem;
}

void AArcaneSprint02Character::BeginPlay()
{
	Super::BeginPlay();
	AbilitySystem->InitAbilityActorInfo(this, this);
	AbilitySystem->AddAttributeSetSubobject(Attributes.Get());
	const FGameplayAttribute ObservedAttributes[] = {
		UArcaneCombatAttributes::GetHealthAttribute(), UArcaneCombatAttributes::GetMaxHealthAttribute(),
		UArcaneCombatAttributes::GetManaAttribute(), UArcaneCombatAttributes::GetMaxManaAttribute(),
		UArcaneCombatAttributes::GetPhysicalAttackAttribute(), UArcaneCombatAttributes::GetMagicalAttackAttribute(),
		UArcaneCombatAttributes::GetPhysicalDefenseAttribute(), UArcaneCombatAttributes::GetMagicalDefenseAttribute()
	};
	for (const FGameplayAttribute& Attribute : ObservedAttributes)
	{
		AbilitySystem->GetGameplayAttributeValueChangeDelegate(Attribute)
			.AddUObject(this, &AArcaneSprint02Character::HandleAttributeChanged, Attribute);
	}
	Attributes->OnDefeated.AddUObject(this, &AArcaneSprint02Character::HandleDefeated);
	StrikeDetector->OnContact.AddUObject(this, &AArcaneSprint02Character::ResolveStrikeContact);
	StrikeDetector->OnWindowEnded.AddUObject(this, &AArcaneSprint02Character::HandleStrikeEnded);
	OnGameplayStateChanged.AddDynamic(this, &AArcaneSprint02Character::HandleGameplayStateChanged);
	if (HasAuthority())
	{
		if (FArcaneCombatEffects::Initialize(*AbilitySystem, AttributeDefaults))
		{
			Report(FormatVitals());
		}
		else
		{
			UE_LOG(LogArcanePrototype, Warning, TEXT("Could not initialize attributes for %s"), *GetName());
		}
	}
}

void AArcaneSprint02Character::EndPlay(const EEndPlayReason::Type EndPlayReason)
{
	RemoveStrikeMapping();
	OnGameplayStateChanged.RemoveDynamic(this, &AArcaneSprint02Character::HandleGameplayStateChanged);
	Super::EndPlay(EndPlayReason);
}

void AArcaneSprint02Character::UnPossessed()
{
	RemoveStrikeMapping();
	StrikeDetector->CloseStrike();
	Super::UnPossessed();
}

void AArcaneSprint02Character::SetupPlayerInputComponent(UInputComponent* PlayerInputComponent)
{
	Super::SetupPlayerInputComponent(PlayerInputComponent);
	UEnhancedInputComponent* Input = Cast<UEnhancedInputComponent>(PlayerInputComponent);
	if (!Input)
	{
		return;
	}
	if (PhysicalStrikeAction)
	{
		Input->BindAction(PhysicalStrikeAction, ETriggerEvent::Started, this, &AArcaneSprint02Character::StartPhysicalStrike);
	}
	if (MagicalStrikeAction)
	{
		Input->BindAction(MagicalStrikeAction, ETriggerEvent::Started, this, &AArcaneSprint02Character::StartMagicalStrike);
	}
	const APlayerController* Player = Cast<APlayerController>(GetController());
	if (Player && StrikeMappingContext)
	{
		RemoveStrikeMapping();
		if (UEnhancedInputLocalPlayerSubsystem* Subsystem =
			ULocalPlayer::GetSubsystem<UEnhancedInputLocalPlayerSubsystem>(Player->GetLocalPlayer()))
		{
			Subsystem->AddMappingContext(StrikeMappingContext, 2);
			StrikeMappingSubsystem = Subsystem;
		}
	}
}

void AArcaneSprint02Character::RemoveStrikeMapping()
{
	if (UEnhancedInputLocalPlayerSubsystem* Subsystem = StrikeMappingSubsystem.Get())
	{
		Subsystem->RemoveMappingContext(StrikeMappingContext);
	}
	StrikeMappingSubsystem.Reset();
}

void AArcaneSprint02Character::StartPhysicalStrike()
{
	StartPrototypeStrike(EArcaneDamageType::Physical);
}

void AArcaneSprint02Character::StartMagicalStrike()
{
	StartPrototypeStrike(EArcaneDamageType::Magical);
}

void AArcaneSprint02Character::StartPrototypeStrike(EArcaneDamageType Type)
{
	if (GetGameplayState() != EArcaneGameplayState::Combat ||
		AbilitySystem->HasMatchingGameplayTag(ArcaneCombatTags::State_Defeated))
	{
		Report(TEXT("Golpe indisponível. Entre em combate com um combatente ativo."));
		return;
	}

	FArcaneStrikeDefinition Strike = PrototypeStrike;
	Strike.DamageType = Type;
	StrikeDetector->OpenStrike(Strike);
}

void AArcaneSprint02Character::ResolveStrikeContact(AActor* Target, const FArcaneStrikeDefinition& Definition,
	FGuid ExecutionId)
{
	IAbilitySystemInterface* Combatant = Cast<IAbilitySystemInterface>(Target);
	UAbilitySystemComponent* TargetAbilitySystem = Combatant ? Combatant->GetAbilitySystemComponent() : nullptr;
	if (!TargetAbilitySystem)
	{
		Report(FString::Printf(TEXT("Contato sem combatente válido: %s"), *GetNameSafe(Target)));
		return;
	}
	const float AppliedDamage = FArcaneCombatEffects::ApplyDamage(*AbilitySystem, *TargetAbilitySystem,
		Definition.DamageType, Definition.Power, DefenseScale);
	const UArcaneCombatAttributes* TargetAttributes = TargetAbilitySystem->GetSet<UArcaneCombatAttributes>();
	const TCHAR* DamageType = Definition.DamageType == EArcaneDamageType::Physical ? TEXT("físico") : TEXT("mágico");
	const FString Vitals = TargetAttributes ? FString::Printf(TEXT(" | Vida %.1f/%.1f | Mana %.1f/%.1f"),
		TargetAttributes->GetHealth(), TargetAttributes->GetMaxHealth(),
		TargetAttributes->GetMana(), TargetAttributes->GetMaxMana()) : FString();
	Report(FString::Printf(TEXT("%s %s | dano %s %.1f%s | golpe %s"),
		AppliedDamage > 0.f ? TEXT("Acerto em") : TEXT("Contato sem dano em"), *GetNameSafe(Target), DamageType,
		AppliedDamage, *Vitals, *ExecutionId.ToString(EGuidFormats::Short)));
}

void AArcaneSprint02Character::HandleStrikeEnded(FGuid ExecutionId, int32 ContactCount)
{
	if (ContactCount == 0)
	{
		Report(FString::Printf(TEXT("Golpe %s não encontrou hurtbox válida."), *ExecutionId.ToString(EGuidFormats::Short)));
	}
}

void AArcaneSprint02Character::HandleAttributeChanged(const FOnAttributeChangeData& Data, FGameplayAttribute Attribute)
{
	OnCombatAttributeChanged.Broadcast(Attribute, Data.OldValue, Data.NewValue);
}

void AArcaneSprint02Character::HandleDefeated(AActor* DefeatedActor)
{
	StrikeDetector->CloseStrike();
	Report(FString::Printf(TEXT("Derrota: %s"), *FormatVitals()));
	OnPrototypeDefeated.Broadcast(DefeatedActor);
}

void AArcaneSprint02Character::HandleGameplayStateChanged(EArcaneGameplayState State, ACharacter* Target)
{
	const bool bInCombat = State == EArcaneGameplayState::Combat;
	AbilitySystem->SetLooseGameplayTagCount(ArcaneCombatTags::State_InCombat, bInCombat ? 1 : 0);
	if (!bInCombat)
	{
		StrikeDetector->CloseStrike();
	}
}

FString AArcaneSprint02Character::FormatVitals() const
{
	return FString::Printf(TEXT("%s | Vida %.1f/%.1f | Mana %.1f/%.1f"), *GetName(),
		Attributes->GetHealth(), Attributes->GetMaxHealth(), Attributes->GetMana(), Attributes->GetMaxMana());
}

void AArcaneSprint02Character::Report(const FString& Message) const
{
	UE_LOG(LogArcanePrototype, Display, TEXT("%s"), *Message);
	if (bShowPrototypeFeedback && GEngine)
	{
		GEngine->AddOnScreenDebugMessage(-1, 4.f, FColor::Cyan, Message);
	}
}
