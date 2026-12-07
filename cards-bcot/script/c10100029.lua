--Ko-Koro, Village of Ice
local s,id=GetID()
function s.initial_effect(c)
    --Activate
    local e0=Effect.CreateEffect(c)
    e0:SetType(EFFECT_TYPE_ACTIVATE)
    e0:SetCode(EVENT_FREE_CHAIN)
    c:RegisterEffect(e0)
    --Attack prevention
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_FIELD)
    e1:SetRange(LOCATION_FZONE)
    e1:SetTargetRange(0,LOCATION_MZONE)
    e1:SetCode(EFFECT_CANNOT_ATTACK)
    e1:SetCondition(s.condition1)
    e1:SetTarget(s.target1)
    c:RegisterEffect(e1)
    --Destruction/targeting protection
    local e2a=Effect.CreateEffect(c)
    e2a:SetType(EFFECT_TYPE_FIELD)
    e2a:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
    e2a:SetRange(LOCATION_FZONE)
    e2a:SetTargetRange(LOCATION_MZONE,0)
    e2a:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
    e2a:SetCondition(s.condition2)
    e2a:SetValue(aux.indoval)
    c:RegisterEffect(e2a)
    local e2b=e2a:Clone()
    e2b:SetProperty(EFFECT_FLAG_SET_AVAILABLE|EFFECT_FLAG_IGNORE_IMMUNE)
    e2b:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
    e2b:SetValue(aux.tgoval)
    c:RegisterEffect(e2b)
    --Negate
    local e3=Effect.CreateEffect(c)
    e3:SetType(EFFECT_TYPE_FIELD)
    e3:SetRange(LOCATION_FZONE)
    e3:SetTargetRange(0,LOCATION_MZONE)
    e3:SetCode(EFFECT_DISABLE)
    e3:SetCondition(s.condition3)
    e3:SetTarget(aux.TRUE)
    c:RegisterEffect(e3)

    Duel.AddCustomActivityCounter(id,ACTIVITY_CHAIN,s.chainfilter)
    aux.GlobalCheck(s,function()
        s[0]=0 --attacks you declared this turn
        s[1]=0 --attacks you declared last turn
        s[2]=0 --cards you destroyed/banished this turn
        s[3]=0 --monster effects you resolved this turn
        local ge1=Effect.CreateEffect(c)
        ge1:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
        ge1:SetCode(EVENT_ATTACK_ANNOUNCE)
        ge1:SetOperation(s.checkop_attacks)
        Duel.RegisterEffect(ge1,0)
        local ge2=Effect.CreateEffect(c)
        ge2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
        ge2:SetCode(EVENT_DESTROYED)
        ge2:SetOperation(s.checkop_leave)
        Duel.RegisterEffect(ge2,0)
        local ge3=Effect.CreateEffect(c)
        ge3:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
        ge3:SetCode(EVENT_REMOVE)
        ge3:SetOperation(s.checkop_leave)
        Duel.RegisterEffect(ge3,0)
        local ge4=Effect.CreateEffect(c)
        ge4:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
        ge4:SetCode(EVENT_CHAIN_SOLVING)
        ge4:SetOperation(s.checkop_res)
        Duel.RegisterEffect(ge4,0)
        -- reset after each cycle
        aux.AddValuesReset(function()
            s[1]=s[0] -- this turn -> last turn
            s[0]=0
            s[2]=0
            s[3]=0
        end)
    end)
end
s.listed_attributes={ATTRIBUTE_WATER}
function s.chainfilter(re,tp,cid)
    return not re:IsActiveType(TYPE_MONSTER)
end
function s.checkop_attacks(e,tp,eg,ep,ev,re,r,rp)
    if ep==tp then s[0]=s[0]+1 end
end
function s.checkfilter_leave(c,p)
    return c:IsPreviousControler(p) and c:IsReason(REASON_EFFECT)
end
function s.checkop_leave(e,tp,eg,ep,ev,re,r,rp)
    if rp==tp then
        local ct=eg:FilterCount(s.checkfilter_leave,nil,1-tp)
        s[2]=s[2]+ct
    end
end
function s.checkop_res(e,tp,eg,ep,ev,re,r,rp)
    if re:IsMonsterEffect() and rp==tp then s[3]=s[3]+1 end
end

function s.condition(e)
    local tp=e:GetHandlerPlayer()
    local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,nil)
    return g:GetCount()>0 and g:GetCount()==g:FilterCount(Card.IsAttribute,nil,ATTRIBUTE_WATER)
end
function s.condition1(e)
    return s.condition(e) and s[1]==0
end
function s.target1(e,c)
    return c:IsStatus(STATUS_SUMMON_TURN|STATUS_FLIP_SUMMON_TURN|STATUS_SPSUMMON_TURN)
end
function s.condition2(e)
    return s.condition(e) and s[2]==0
end
function s.condition3(e)
    return s.condition(e) and s[3]==0
end