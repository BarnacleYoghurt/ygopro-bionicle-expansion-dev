--Turaga Nuju
local s,id=GetID()
function s.initial_effect(c)
    --Link Summon
    Link.AddProcedure(c,nil,2,2,s.check0)
    c:EnableReviveLimit()
    --Protect
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
    e1:SetProperty(EFFECT_FLAG_DELAY|EFFECT_FLAG_DAMAGE_STEP|EFFECT_FLAG_CARD_TARGET)
    e1:SetRange(LOCATION_MZONE)
    e1:SetCode(EVENT_SPSUMMON_SUCCESS)
    e1:SetTarget(s.target1)
    e1:SetOperation(s.operation1)
    c:RegisterEffect(e1)
    --Flip/Bounce
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_POSITION|CATEGORY_TOHAND)
    e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
    e2:SetRange(LOCATION_MZONE)
    e2:SetTarget(s.target2)
    e2:SetOperation(s.operation2)
    e2:SetCountLimit(1)
    c:RegisterEffect(e2)
end
function s.filter0(c)
    return c:IsAttribute(ATTRIBUTE_WATER) and c:IsRace(RACE_WARRIOR)
end
function s.check0(g,lc)
    return g:IsExists(s.filter0,1,nil)
end
function s.target1(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return chkc:IsLocation(LOCATION_SZONE) and chkc:IsControler(tp) end
    if chk==0 then return Duel.IsExistingTarget(Card.IsSpellTrap,tp,LOCATION_ONFIELD,0,1,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
    Duel.SelectTarget(tp,Card.IsSpellTrap,tp,LOCATION_ONFIELD,0,1,1,nil)
end
function s.operation1(e,tp,eg,ep,ev,re,r,rp)
    local tc=Duel.GetFirstTarget()
    if tc:IsRelateToEffect(e) then
        local e1=Effect.CreateEffect(e:GetHandler())
        e1:SetDescription(aux.Stringid(id,2))
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetProperty(EFFECT_FLAG_CLIENT_HINT)
        e1:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
        e1:SetCondition(s.condition1_1)
        e1:SetValue(1)
        e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,2)
        tc:RegisterEffect(e1)
    end
end
function s.filter1_1(c)
    return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_WATER)
end
function s.condition1_1(e)
    return Duel.IsExistingMatchingCard(s.filter1_1,e:GetHandlerPlayer(),LOCATION_MZONE,0,1,nil)
end
function s.filter2(c,e,tp)
    return c:IsCanBeEffectTarget(e) and (
        (c:IsFaceup() and c:IsCanTurnSet()) or
        (c:IsControler(1-tp) and c:IsAbleToHand())
    )
end
function s.target2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return false end
    if chk==0 then
        return Duel.IsExistingTarget(aux.AND(Card.IsFaceup,Card.IsCanTurnSet),tp,LOCATION_MZONE,0,1,nil)
           and Duel.IsExistingTarget(Card.IsAbleToHand,tp,0,LOCATION_ONFIELD,1,nil)
    end
    local g=Duel.GetMatchingGroup(s.filter2,tp,LOCATION_MZONE,LOCATION_ONFIELD,nil,e,tp)
    local max=g:FilterCount(Card.IsControler,nil,tp)
    max=math.min(max,#g-max)
    local rescon=
        function (sg,e,tp,mg)
            local ct1=sg:FilterCount(Card.IsControler,nil,tp)
            local ct2=#sg-ct1
            return ct1==ct2,(ct1>max or ct2>max)
        end
    local tg=aux.SelectUnselectGroup(g,e,tp,2,2*max,rescon,1,tp,HINTMSG_TARGET,rescon)
    local tg1=tg:Filter(Card.IsControler,nil,tp)
    local tg2=tg:Filter(Card.IsControler,nil,1-tp)

    Duel.SetTargetCard(tg)
    Duel.SetOperationInfo(0,CATEGORY_POSITION,tg1,#tg1,0,0)
    Duel.SetOperationInfo(0,CATEGORY_TOHAND,tg2,#tg2,0,0)
end
function s.operation2(e,tp,eg,ep,ev,re,r,rp)
    local tg=Duel.GetTargetCards(e)
    local tg1=tg:Filter(Card.IsControler,nil,tp)
    local tg2=tg:Filter(Card.IsControler,nil,1-tp)
    if #tg1>0 then Duel.ChangePosition(tg1,POS_FACEDOWN_DEFENSE) end
    if #tg2>0 then Duel.SendtoHand(tg2,nil,REASON_EFFECT) end
end
