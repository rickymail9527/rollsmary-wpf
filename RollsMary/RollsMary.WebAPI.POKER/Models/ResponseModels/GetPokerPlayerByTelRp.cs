using Newtonsoft.Json;
using RollsMary.WebAPI.POKER.Models.ResponseModels;
using System.Collections.Generic;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {
    public class GetPokerPlayerByTelRp : ResponseBaseModel {
        [JsonProperty(PropertyName = "id")]
        public long? ID { get; set; }

        [JsonProperty(PropertyName = "token")]
        public string Token { get; set; }

        [JsonProperty(PropertyName = "is_temporary_password")]
        public bool IsTemporaryPassword { get; set; }

        [JsonProperty(PropertyName = "is_active")]
        public bool IsActive { get; set; }

        [JsonProperty(PropertyName = "is_reset_password")]
        public bool IsResetPassword { get; set; }

        [JsonProperty(PropertyName = "user")]
        public List<UserItem> User { get; set; }

        [JsonProperty(PropertyName = "bind_user_count")]
        public int? BindUserCount { get; set; }

        [JsonProperty(PropertyName = "auth_id")]
        public long? AuthID { get; set; }

        [JsonProperty(PropertyName = "agent_id")]
        public long? AgentID { get; set; }

        [JsonProperty(PropertyName = "active_status")]
        public string ActiveStatus { get; set; }

        [JsonProperty(PropertyName = "active_code")]
        public string ActiveCode { get; set; }

        [JsonProperty(PropertyName = "captcha_type")]
        public string CaptchaType { get; set; }

    }
    public class UserItem {
        [JsonProperty(PropertyName = "id")]
        public long? ID { get; set; }

        [JsonProperty(PropertyName = "status")]
        public string Status { get; set; }

        [JsonProperty(PropertyName = "member_id")]
        public int MemberID { get; set; }

        [JsonProperty(PropertyName = "agent_type")]
        public string AgentType { get; set; }

        [JsonProperty(PropertyName = "agent_code")]
        public string AgentCode { get; set; }

        [JsonProperty(PropertyName = "old_agent_code")]
        public string OldAgentCode { get; set; }

        [JsonProperty(PropertyName = "agent_code_in")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agent_cn_name")]
        public string AgentCnName { get; set; }

        [JsonProperty(PropertyName = "agent_en_name")]
        public string AgentEnName { get; set; }

        [JsonProperty(PropertyName = "account_type_name")]
        public string AccountTypeName { get; set; }

        [JsonProperty(PropertyName = "agent_tiers")]
        public string AgentTiers { get; set; }

        [JsonProperty(PropertyName = "card_no")]
        public string CardNo { get; set; }

        [JsonProperty(PropertyName = "active")]
        public bool Active { get; set; }

        [JsonProperty(PropertyName = "mobile_id")]
        public int MobileID { get; set; }

        [JsonProperty(PropertyName = "is_reset_password")]
        public bool IsResetPassword { get; set; }

        [JsonProperty(PropertyName = "is_same")]
        public bool IsSame { get; set; }

        [JsonProperty(PropertyName = "match_dynamic_password")]
        public bool MatchDynamicPassword { get; set; }

        [JsonProperty(PropertyName = "activeStatus")]
        public string ActiveStatus { get; set; }

        [JsonProperty(PropertyName = "members")]
        public List<MemberItem> Members { get; set; }
    }

    public class MemberItem {
        [JsonProperty(PropertyName = "id")]
        public long? ID { get; set; }

        [JsonProperty(PropertyName = "status")]
        public string Status { get; set; }

        [JsonProperty(PropertyName = "member_id")]
        public int MemberID { get; set; }

        [JsonProperty(PropertyName = "agent_type")]
        public string AgentType { get; set; }

        [JsonProperty(PropertyName = "agent_code")]
        public string AgentCode { get; set; }

        [JsonProperty(PropertyName = "old_agent_code")]
        public string OldAgentCode { get; set; }

        [JsonProperty(PropertyName = "agent_cn_name")]
        public string AgentCNName { get; set; }

        [JsonProperty(PropertyName = "agent_en_name")]
        public string AgentEnName { get; set; }

        [JsonProperty(PropertyName = "account_type_name")]
        public string AccountTypeName { get; set; }

        [JsonProperty(PropertyName = "agent_tiers")]
        public string AgentTiers { get; set; }

        [JsonProperty(PropertyName = "card_no")]
        public int CardNo { get; set; }

        [JsonProperty(PropertyName = "active")]
        public bool Active { get; set; }

        [JsonProperty(PropertyName = "mobile_id")]
        public int MobileID { get; set; }

        [JsonProperty(PropertyName = "is_reset_password")]
        public bool IsResetPassword { get; set; }

        [JsonProperty(PropertyName = "match_dynamic_password")]
        public bool MatchDynamicPassword { get; set; }

        [JsonProperty(PropertyName = "is_same")]
        public bool IsSame { get; set; }
    }
}
