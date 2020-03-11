using Newtonsoft.Json;
using RollsMary.WebAPI.POKER.Models.ResponseModels;
using System.Collections.Generic;

namespace RollsMary.WebAPI.POKER.Models.RequestModels {
    public class GetPokerSwitchAccountInfoRp : ResponseBaseModel {
        [JsonProperty(PropertyName = "id")]
        public long? ID { get; set; }

        [JsonProperty(PropertyName = "status")]
        public string Status { get; set; }

        [JsonProperty(PropertyName = "tel_code")]
        public string TelCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string Tel { get; set; }

        [JsonProperty(PropertyName = "chat_identifier")]
        public string ChatIdentifier { get; set; }

        [JsonProperty(PropertyName = "account_type")]
        public string AccountType { get; set; }

        [JsonProperty(PropertyName = "accredit_activity")]
        public string AccreditActivity { get; set; }

        [JsonProperty(PropertyName = "current_account")]
        public CurrentUserItem CurrentAccount { get; set; }

        [JsonProperty(PropertyName = "users")]
        public List<UserItem> Users { get; set; }

        [JsonProperty(PropertyName = "token")]
        public string Token { get; set; }
    }


    public class CurrentUserItem {
        [JsonProperty(PropertyName = "id")]
        public long? ID { get; set; }

        [JsonProperty(PropertyName = "tg_member_id")]
        public int? TgMemberID { get; set; }

        [JsonProperty(PropertyName = "tg_member_no")]
        public string TgMemberNo { get; set; }

        [JsonProperty(PropertyName = "acsid")]
        public string AcsID { get; set; }

        [JsonProperty(PropertyName = "sex")]
        public int? Sex { get; set; }

        [JsonProperty(PropertyName = "member_id")]
        public int MemberID { get; set; }

        [JsonProperty(PropertyName = "agent_type")]
        public string AgentType { get; set; }

        [JsonProperty(PropertyName = "user_type")]
        public string UserType { get; set; }

        [JsonProperty(PropertyName = "agent_code_in")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agent_code")]
        public string AgentCode { get; set; }

        [JsonProperty(PropertyName = "old_agent_code")]
        public string OldAgentCode { get; set; }

        [JsonProperty(PropertyName = "agent_cn_name")]
        public string AgentCnName { get; set; }

        [JsonProperty(PropertyName = "agent_en_name")]
        public string AgentEnName { get; set; }

        [JsonProperty(PropertyName = "avatar_url")]
        public string AvatarUrl { get; set; }

        [JsonProperty(PropertyName = "account_type_name")]
        public string AccountTypeName { get; set; }

        [JsonProperty(PropertyName = "agent_tiers")]
        public string AgentTiers { get; set; }

        [JsonProperty(PropertyName = "card_no")]
        public string CardNo { get; set; }

        [JsonProperty(PropertyName = "auth_id")]
        public long? AuthID { get; set; }

        [JsonProperty(PropertyName = "permissions")]
        public PermissionItem Permissions { get; set; }

        [JsonProperty(PropertyName = "albumbadge")]
        public int? Albumbadge { get; set; }

        [JsonProperty(PropertyName = "chatbadge")]
        public int? Chatbadge { get; set; }

        [JsonProperty(PropertyName = "can_ivr")]
        public bool CanIvr { get; set; }

        [JsonProperty(PropertyName = "can_set_ivr")]
        public bool CanSetIvr { get; set; }

        [JsonProperty(PropertyName = "can_reset_ivr")]
        public bool CanResetIvr { get; set; }
    }

    public class PermissionItem {

    }
}
