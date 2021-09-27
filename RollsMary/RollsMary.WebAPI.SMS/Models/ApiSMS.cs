using RollsMary.Share.Helper;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SMS.Models {
    // 1   Get Agent(戶口信息)
    public class AgentInfoLst : WsMsg {
        public List<AgentInfo> data { get; set; }
        public AgentInfoLst() {
            this.Reset();
        }
        public override void Reset() {
            base.Reset();
            data = new List<AgentInfo>();
        }
    }

    public class AgentInfo {
        public string acsid { get; set; }
        public string agent_type { get; set; }
        public string agent_code_in { get; set; }
        public string account_type_code { get; set; }
        public string old_agent_code { get; set; }
        public string agent_code { get; set; }
        public string agent_cn_name { get; set; }
        public string agent_en_name { get; set; }
        public string sex { get; set; }
        public string account_type_name { get; set; }
        public string account_subtype_name { get; set; }
        public char highly_valued { get; set; }
        public string card_no { get; set; }
        public string nationality { get; set; }
        public DateTime? birth_date { get; set; }
        public string id_card_no { get; set; }
        public string id_card_type { get; set; }
        public string tel_code { get; set; }
        public string tel { get; set; }
        public string bindingSunApp { get; set; }
        public string sms_language { get; set; }
        public string status { get; set; }
        public string location { get; set; }
        public int company_no { get; set; }
        public string company_name { get; set; }
        public string agent_tiers { get; set; }
        public char is_activate_poker { get; set; }
    }

    public class AgentSMSByPhoneNoBySequenceLst : WsMsg {
        public List<AgentSMSByPhoneNoBySequence> data { get; set; }

        public AgentSMSByPhoneNoBySequenceLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();

            data = new List<AgentSMSByPhoneNoBySequence>();
        }
    }

    public class AgentSMSByPhoneNoBySequence {
        public string agent_codein { get; set; }
        public string sms_type_TT { get; set; }
        public string sms_type { get; set; }
        public string sms_grp_TT { get; set; }
        public string sms_grp { get; set; }
        public DateTime? datetime { get; set; }
        public string company_no_TT { get; set; }
        public int company_no { get; set; }
        public long messageid { get; set; }
        public string company_name { get; set; }
        public string sms_message { get; set; }
    }

    public class AgentSMSByPhoneNoBySequenceAllGrpLst : WsMsg {
        public List<AgentSMSByPhoneNoBySequenceAllGrp> data { get; set; }

        public AgentSMSByPhoneNoBySequenceAllGrpLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();

            data = new List<AgentSMSByPhoneNoBySequenceAllGrp>();
        }
    }

    public class AgentSMSByPhoneNoBySequenceAllGrp {
        public int sms_count { get; set; }
        public string sms_grp { get; set; }
        public List<AgentSMSByPhoneNoBySequence> sms_data { get; set; }
    }

    public class LookUpLangLst : WsMsg {

        public List<LookUpLang> data { get; set; }
        public LookUpLangLst() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
            data = new List<LookUpLang>();
        }
    }
    public class LookUpLang {
        public string Key { get; set; }
        public string Code { get; set; }
        public string Lang { get; set; }
        public string Value { get; set; }
    }
}