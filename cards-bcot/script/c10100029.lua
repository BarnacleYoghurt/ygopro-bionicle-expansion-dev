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
        s[0]={} --attacks declared by each player this turn
        s[1]={} --attacks declared by each player last turn
        s[2]={} --cards each player destroyed/banished this turn
        s[3]={} --monster effects each player resolved this turn
        --Q: Why do we always need to count for both players?
        --A: The checks below don't have a meaningful tp, and if the card
        --   changes control we could theoretically need the information.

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
            s[0]={}
            s[2]={}
            s[3]={}
        end)
    end)
end
s.listed_attributes={ATTRIBUTE_WATER}
function s.chainfilter(re,tp,cid)
    return not re:IsActiveType(TYPE_MONSTER)
end
function s.checkop_attacks(e,tp,eg,ep,ev,re,r,rp)
    if s[0][ep]==nil then s[0][ep]=0 end
    s[0][ep]=s[0][ep]+1
end
function s.checkfilter_leave(c,p)
    return c:IsPreviousControler(p) and c:IsReason(REASON_EFFECT)
end
function s.checkop_leave(e,tp,eg,ep,ev,re,r,rp)
    if s[2][rp]==nil then s[2][rp]=0 end
    local ct=eg:FilterCount(s.checkfilter_leave,nil,1-rp)
    s[2][rp]=s[2][rp]+ct
end
function s.checkop_res(e,tp,eg,ep,ev,re,r,rp)
    if s[3][rp]==nil then s[3][rp]=0 end
    if re:IsMonsterEffect() then s[3][rp]=s[3][rp]+1 end
end

function s.condition(e)
    local tp=e:GetHandlerPlayer()
    local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,nil)
    return g:GetCount()>0 and g:GetCount()==g:FilterCount(Card.IsAttribute,nil,ATTRIBUTE_WATER)
end
function s.condition1(e)
    local ct=s[1][e:GetHandlerPlayer()] or 0
    return s.condition(e) and ct==0
end
function s.target1(e,c)
    return c:IsStatus(STATUS_SUMMON_TURN|STATUS_FLIP_SUMMON_TURN|STATUS_SPSUMMON_TURN)
end
function s.condition2(e)
    local ct=s[2][e:GetHandlerPlayer()] or 0
    return s.condition(e) and ct==0
end
function s.condition3(e)
    local ct=s[3][e:GetHandlerPlayer()] or 0
    return s.condition(e) and ct==0
end