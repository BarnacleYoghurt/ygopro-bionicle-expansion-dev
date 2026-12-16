--Bohrok Kalifornication
local s,id=GetID()
function s.initial_effect(c)
    --Activate
    local e0=Effect.CreateEffect(c)
    e0:SetType(EFFECT_TYPE_ACTIVATE)
    e0:SetCode(EVENT_FREE_CHAIN)
    e0:SetHintTiming(TIMING_MAIN_END)
    c:RegisterEffect(e0)
    --Activate in same turn
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetType(EFFECT_TYPE_SINGLE)
    e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
    e1:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
    e1:SetCondition(s.condition1)
    c:RegisterEffect(e1)
    --Special Summon and attach
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e2:SetType(EFFECT_TYPE_QUICK_O)
    e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
    e2:SetRange(LOCATION_SZONE)
    e2:SetCode(EVENT_FREE_CHAIN)
    e2:SetHintTiming(TIMING_MAIN_END)
    e2:SetCondition(function() return Duel.IsMainPhase() end)
    e2:SetCost(s.cost2)
    e2:SetTarget(s.target2)
    e2:SetOperation(s.operation2)
    e2:SetCountLimit(1,id)
    c:RegisterEffect(e2)
end
s.listed_series={0xb08,0xb09,0xb0a}
function s.condition1(e)
    local tp=e:GetHandlerPlayer()
    return Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_ONFIELD,1,nil)
end
function s.filter2a(c,e,tp)
    return (c:IsSetCard(0xb08) or c:IsSetCard(0xb09)) and (c:IsLocation(LOCATION_HAND) or c:IsFaceup()) and c:IsAbleToGraveAsCost()
       and Duel.IsExistingMatchingCard(s.filter2d,tp,LOCATION_EXTRA,0,1,nil,e,tp,c)
end
function s.filter2b(c,e,tp)
    return c:IsSetCard(0xb0a) and c:IsMonster() and c:IsAbleToRemoveAsCost()
       and Duel.IsExistingMatchingCard(s.filter2d,tp,LOCATION_EXTRA,0,1,nil,e,tp,nil)
end
function s.filter2c(c)
    return c:IsSetCard(0xb08) and c:IsMonster()
end
function s.filter2d(c,e,tp,sc)
    return c:IsSetCard(0xb08) and c:IsType(TYPE_XYZ) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
        and Duel.GetLocationCountFromEx(tp,tp,sc,c)>0
end
function s.cost2(e,tp,eg,ep,ev,re,r,rp,chk)
    local bg=Duel.GetMatchingGroup(s.filter2b,tp,LOCATION_EXTRA,0,nil,e,tp)
    local b1=Duel.IsExistingMatchingCard(s.filter2a,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,nil,e,tp)
    local b2=bg:GetClassCount(Card.GetCode)>1
    if chk==0 then return b1 or b2 end
    local op=Duel.SelectEffect(tp,
        {b1,aux.Stringid(id,2)},
        {b2,aux.Stringid(id,3)})
    if op==1 then
        local g=Duel.SelectMatchingCard(tp,s.filter2a,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,1,nil,e,tp)
        Duel.SendtoGrave(g,REASON_COST)
    else
        local g=aux.SelectUnselectGroup(bg,e,tp,2,2,aux.dncheck,1,tp,HINTMSG_REMOVE)
        Duel.Remove(g,POS_FACEUP,REASON_COST)
    end
end
function s.target2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return false end
    if chk==0 then return Duel.IsExistingTarget(s.filter2c,tp,LOCATION_GRAVE,0,1,nil) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
    local g=Duel.SelectTarget(tp,s.filter2c,tp,LOCATION_GRAVE,0,1,2,nil)
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
    Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,g,1,0,0)
end
function s.operation2(e,tp,eg,ep,ev,re,r,rp)
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local g=Duel.SelectMatchingCard(tp,s.filter2d,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,nil)
    if #g>0 then
        local tg=Duel.GetTargetCards(e)
        if Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0 then
            local tc=g:GetFirst()
            if #tg>0 then
                Duel.Overlay(tc,tg)
            end

            aux.DelayedOperation(tc,PHASE_END,id,e,tp,
                function(ag) Duel.SendtoDeck(ag,nil,SEQ_DECKSHUFFLE,REASON_EFFECT) end,
                function(_,_,tp) return not Duel.IsTurnPlayer(tp) end,
                RESET_PHASE+PHASE_END+RESET_OPPO_TURN,1,aux.Stringid(id,4)
            )
        end
    end
end