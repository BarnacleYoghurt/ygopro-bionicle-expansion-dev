--Matoran Scribe Jaa
local s,id=GetID()
function s.initial_effect(c)
    --Special Summon self
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_FIELD)
    e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
    e1:SetRange(LOCATION_HAND)
    e1:SetCode(EFFECT_SPSUMMON_PROC)
    e1:SetCondition(s.condition1)
    e1:SetTarget(s.target1)
    e1:SetOperation(s.operation1)
    e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
    c:RegisterEffect(e1)
    --Special Summon another
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,0))
    e2:SetCategory(CATEGORY_TODECK|CATEGORY_SPECIAL_SUMMON)
    e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
    e2:SetProperty(EFFECT_FLAG_DELAY|EFFECT_FLAG_CARD_TARGET)
    e2:SetCode(EVENT_TO_GRAVE)
    e2:SetTarget(s.target2)
    e2:SetOperation(s.operation2)
    e2:SetCountLimit(1,{id,1})
    c:RegisterEffect(e2)
end
s.listed_series={0xb01}
function s.filter1(c,tp)
    return c:IsSpellTrap() and c:IsAbleToRemoveAsCost() and Duel.GetMZoneCount(tp,c)>0
end
function s.condition1(e,c)
    if c==nil then return true end
    local tp=c:GetControler()
    local g=Duel.GetMatchingGroup(s.filter1,tp,LOCATION_HAND|LOCATION_ONFIELD,0,nil,tp)
    return aux.SelectUnselectGroup(g,e,tp,1,1,nil,0)
end
function s.target1(e,tp,eg,ep,ev,re,r,rp,chk,c)
    local g=Duel.GetMatchingGroup(s.filter1,tp,LOCATION_HAND|LOCATION_ONFIELD,0,c,tp,false)
    local rg=aux.SelectUnselectGroup(g,e,tp,1,1,nil,1,tp,HINTMSG_REMOVE,nil,nil,true)
    if #rg>0 then
        rg:KeepAlive()
        e:SetLabelObject(rg)
        return true
    end
    return false
end
function s.operation1(e,tp,eg,ep,ev,re,r,rp)
    local rg=e:GetLabelObject()
    if not rg then return end
    Duel.Remove(rg,POS_FACEUP,REASON_COST)
    rg:DeleteGroup()
end
function s.filter2a(c)
    return c:IsSpellTrap() and c:IsFaceup() and c:IsAbleToDeck()
end
function s.filter2b(c,e,tp)
    return c:IsAttribute(ATTRIBUTE_WATER) and c:IsSetCard(0xb01) and not c:IsCode(id) and c:IsCanBeSpecialSummoned(e,0,tp,tp,false,false)
end
function s.target2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then return s.filter2a(chkc) and chkc:IsLocation(LOCATION_REMOVED) and chkc:IsControler(tp) end
    if chk==0 then
        return Duel.IsExistingTarget(s.filter2a,tp,LOCATION_REMOVED,0,1,nil) 
           and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.filter2b,tp,LOCATION_GRAVE,0,1,nil,e,tp) 
    end
      Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
      local g=Duel.SelectTarget(tp,s.filter2a,tp,LOCATION_REMOVED,0,1,1,nil)
      Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,0,0)
      Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
function s.operation2(e,tp,eg,ep,ev,re,r,rp)
    local tc=Duel.GetFirstTarget()
    if tc:IsRelateToEffect(e) and Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0 and
       Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
        local g=Duel.SelectMatchingCard(tp,s.filter2b,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
        if Duel.SpecialSummonStep(g:GetFirst(),0,tp,tp,false,false,POS_FACEUP) then
            local e1=Effect.CreateEffect(e:GetHandler())
            e1:SetType(EFFECT_TYPE_SINGLE)
            e1:SetCode(EFFECT_DISABLE)
            e1:SetReset(RESET_EVENT|RESETS_STANDARD)
            g:GetFirst():RegisterEffect(e1)
            local e2=Effect.CreateEffect(e:GetHandler())
            e2:SetType(EFFECT_TYPE_SINGLE)
            e2:SetCode(EFFECT_DISABLE_EFFECT)
            e2:SetReset(RESET_EVENT|RESETS_STANDARD)
            g:GetFirst():RegisterEffect(e2)
            -- Cannot Special Summon, except with Spell/Trap effects
            local e3=Effect.CreateEffect(e:GetHandler())
            e3:SetType(EFFECT_TYPE_FIELD)
            e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_CANNOT_DISABLE)
            e3:SetRange(LOCATION_MZONE)
            e3:SetTargetRange(1,0)
            e3:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
            e3:SetCondition(s.condition2_3)
            e3:SetTarget(s.target2_3)
            e3:SetReset(RESET_EVENT|RESETS_STANDARD)
            g:GetFirst():RegisterEffect(e3)
        end
        Duel.SpecialSummonComplete()
    end
end
function s.condition2_3(e)
    return e:GetHandler():IsControler(e:GetOwnerPlayer())
end
function s.target2_3(e,c,sump,sumtype,sumpos,targetp,se)
    return not (se and se:IsSpellTrapEffect())
end