using System;
using System.Collections.Generic;

namespace RollsMary.Share.Models {

    public class SetRequest {
        public string license_key { get; set; }
        public string sys_source { get; set; }
        public string sys_function { get; set; }
        public string agentcodein { get; set; }
        public string agentcodein_auth { get; set; }
        public string guid { get; set; }
        public string dial_code { get; set; }
        public string tel { get; set; }
        public string verify_digits { get; set; }


        public List<TG_SetExpTransfer> TG_SetExpTransfer_Data { get; set; }
        public List<SUN_SetTransferCentre_Data> SUN_SetTransferCentre_Data { get; set; }
        public List<SUN_SetIVR_Data> SUN_SetIVR_Data { get; set; }
        public List<SUN_APPIVR_Data> SUN_APPIVR_Data { get; set; }
        public List<SunTrip_SyncExpense_Data> SunTrip_SyncExpense_Data { get; set; }
        public List<BTM_SubmitExpense_Data> BTM_SubmitExpense_Data { get; set; }


        public SetRequest() {
            TG_SetExpTransfer_Data = new List<TG_SetExpTransfer>();
            SUN_SetTransferCentre_Data = new List<SUN_SetTransferCentre_Data>();
            SUN_SetIVR_Data = new List<SUN_SetIVR_Data>();
            SUN_APPIVR_Data = new List<SUN_APPIVR_Data>();
            SunTrip_SyncExpense_Data = new List<SunTrip_SyncExpense_Data>();
            BTM_SubmitExpense_Data = new List<BTM_SubmitExpense_Data>();
        }
    }
    public class TG_SetExpTransfer {
        public string wAgentCodeIn { get; set; }
        public int wAmount { get; set; }
        public string wCurrCode { get; set; }
        public string wCompNo { get; set; }
        public string wDesc { get; set; }
        public string wGUID { get; set; }
    }

    public class SUN_SetTransferCentre_Data {
        public string wAgentCodeIn { get; set; }
        public string wCName { get; set; }

        public string wAgentCodeIn_auth { get; set; }
        public string wCName_auth { get; set; }

        public string wCurrCode { get; set; }
        public decimal wAmount { get; set; }

        public List<SUN_SetTransferCentre_Sub_Data> Sub_Data { get; set; }

        public SUN_SetTransferCentre_Data() {
            Sub_Data = new List<SUN_SetTransferCentre_Sub_Data>();
        }
    }
    public class SUN_SetTransferCentre_Sub_Data {
        public string wAgentCodeIn { get; set; }
        public string wCName { get; set; }

        public string wCurrCode { get; set; }
        public decimal wAmount { get; set; }

    }

    public class SUN_APPIVR_Data {
        public string Ext_In { get; set; }
        public string Ext_Out { get; set; }
        public string Device { get; set; }
        public string action { get; set; }
    }

    public class SUN_SetIVR_Data {
        public string wAgentCodeIn { get; set; }
        public string wIVR_Old { get; set; }
        public string wIVR_New { get; set; }
        public string wIVR_Confirm { get; set; }
    }

    public class SetResetOTP {
        public string license_key { get; set; }
        public string sys_source { get; set; }
        public long wRequestID { get; set; }
    }

    public class SunTrip_SyncExpense_Data {
        public string operation { get; set; }

        public long refundAcsRowId { get; set; }

        public long acsRowId { get; set; }

        public string dataSource { get; set; }

        public int compNo { get; set; }

        public string agentCodeIn { get; set; }

        public string customerName { get; set; }

        public DateTime debitDate { get; set; }

        public DateTime expenseDatetime { get; set; }

        public string type { get; set; }

        public int unit { get; set; }

        public Decimal unitPrice { get; set; }

        public string voucherNo { get; set; }
        public string referenceNo { get; set; }

        public Decimal debitAmount { get; set; }

        public Decimal expenseAmount { get; set; }

        public string remark { get; set; }

        public string expCategory { get; set; }
    }

    public class BTM_SubmitExpense_Data {

        public string agent_codein { get; set; }
        public string btm_card_no { get; set; }
        public string currency { get; set; }
        public Decimal amount { get; set; }
        public string tx_type { get; set; }
        public string pos_position { get; set; }
        public string exp_remarks { get; set; }
        public string token { get; set; }

    }

}