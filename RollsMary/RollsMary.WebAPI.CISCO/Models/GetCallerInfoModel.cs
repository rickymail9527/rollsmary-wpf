using Newtonsoft.Json;


namespace RollsMary.WebAPI.CISCO.Models {

    public class GetCallerInfoModel {
        [JsonProperty(PropertyName = "license_key")]
        public string wLicenseKey { get; set; }
        [JsonProperty(PropertyName = "dial_Code")]
        public string wDialCode { get; set; }
        [JsonProperty(PropertyName = "tel")]
        public string wTel { get; set; }
    }

    public class GetCallerInfo_StaffModel {
        [JsonProperty(PropertyName = "number")]
        public string pNumber { get; set; }
    }

    public class CallerInfoDataLst {
        [JsonProperty(PropertyName = "type")]
        public string wType { get; set; }

        [JsonProperty(PropertyName = "tel_no")]
        public string wTel { get; set; }

        [JsonProperty(PropertyName = "agent_code")]
        public string wAgentCode { get; set; }

        [JsonProperty(PropertyName = "agent_cname")]
        public string wCName { get; set; }

        [JsonProperty(PropertyName = "agent_identity")]
        public string wAgent_identity { get; set; }

        [JsonProperty(PropertyName = "agent_identityRemark")]
        public string wAgentIdentityRemark { get; set; }

        [JsonProperty(PropertyName = "staff_name")]
        public string wStaffCName { get; set; }

        [JsonProperty(PropertyName = "staff_extno")]
        public string wStaffExtNo { get; set; }

        [JsonProperty(PropertyName = "staff_position")]
        public string wStaffTitle { get; set; }

        [JsonProperty(PropertyName = "staff_Dept")]
        public string wStaffDept { get; set; }

        [JsonProperty(PropertyName = "sex")]
        public string wSex { get; set; }

        [JsonProperty(PropertyName = "spoken_lang")]
        public string wLang { get; set; }

        [JsonProperty(PropertyName = "agent_vipLevel")]
        public string wAccountType { get; set; }

        [JsonProperty(PropertyName = "agent_vipLevel_remark")]
        public string wAccountTypeName { get; set; }

        [JsonProperty(PropertyName = "is_highly_valued")]
        public string wIsHighlyValued { get; set; }

        [JsonProperty(PropertyName = "is_au_car")]
        public string wIsAuCar { get; set; } = "N";

        [JsonProperty(PropertyName = "is_freeze_service")]
        public string wIsFreezeService { get; set; } = "N";

        [JsonProperty(PropertyName = "record_count")]
        public int wRecordCount { get; set; }

    }
}