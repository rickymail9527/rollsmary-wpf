using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace SCService.Models
{
    public class RequestM
    {
        public class SunTrip_SyncExpense_DataM //1.1d
        {
            public int acsRowId { get; set; }
            public string dataSource { get; set; }
            public int compNo { get; set; }
            public string agentCodeIn { get; set; }
            public string customerName { get; set; }
            public string debitDate { get; set; }
            public string expenseDatetime { get; set; }
            public string type { get; set; }
            public int unit { get; set; }
            public decimal unitPrice { get; set; }
            public string voucherNo { get; set; }
            public string referenceNo { get; set; }
            public decimal debitAmount { get; set; }
            public decimal expenseAmount { get; set; }
            public string remark { get; set; }
            public string expCategory { get; set; }
        }
        public class TG_SetExpTransfer_DataM
        {
            public string wAgentCodeIn { get; set; }
            public int wAmount { get; set; }
            public string wCurrCode { get; set; }
            public string wCompNo { get; set; }
            public string wDesc { get; set; }
            public string wGUID { get; set; }
        }
        public class SUN_SetTransferCentre_DataM
        {
            public string wAgentCodeIn { get; set; }
            public string wCName { get; set; }
            public string wAgentCodeIn_Auth { get; set; }
            public string wCName_Auth { get; set; }
            public string wCurrCode { get; set; }
            public int wAmount { get; set; }
            public List<Sub_DataM> Sub_Data { get; set; }
        }
        public class Sub_DataM
        {
            public string wAgentCodeIn { get; set; }
            public string wCName { get; set; }
            public string wCurrCode { get; set; }
            public int wAmount { get; set; }
        }
        public class SUN_SetIVR_DataM
        {
            public string wAgentCodeIn { get; set; }
            public string wIVR_Old { get; set; }
            public string wIVR_New { get; set; }
            public string wIVR_Confirm { get; set; }
        }
        public string license_key { get; set; }
        public string agentcodein { get; set; }
        public string agentcodein_auth { get; set; }
        public string sys_source { get; set; }
        public string sys_function { get; set; }
        public string guid { get; set; }
        public string dial_code { get; set; }
        public string tel { get; set; }
        public string successURL { get; set; }
        public string failURL { get; set; }
        public List<TG_SetExpTransfer_DataM>TG_SetExpTransfer_Data { get; set; }
        public List<SUN_SetTransferCentre_DataM>SUN_SetTransferCentre_Data { get; set; }
        public List<SUN_SetIVR_DataM> SUN_SetIVR_Data { get; set; }
        public List<SunTrip_SyncExpense_DataM> SunTrip_SyncExpense_Data { get; set; }
        public string scRemark { get; set; }
        public string lang_code { get; set; }
    }
}