using System;
using System.Collections.Generic;

namespace RollsMary.Share.Models.SUNERP_EX {
    public class GetRptRemittanceTranModel{
        
        public long RowID { get; set; }
        public string RefNo { get; set; }
        public string Location { get; set; }
        public int CompNo { get; set; }
        public string CageCodeIn { get; set; }
        public string CageCName { get; set; }
        public DateTime RemittanceDate { get; set; }
        public DateTime CrtTimestamp { get; set; }
        public string AgentCodeIn { get; set; }
        public string TranType { get; set; }
        public string FromCurrCode { get; set; }
        public double Amt { get; set; }
        public double FxRate { get; set; }
        public double FxRateDiv { get; set; }
        public string ToCurrCode { get; set; }
        public double HandlingRate { get; set; }
        public double HandlingAmt { get; set; }
        public double TransferredAmt { get; set; }
        public double RefundAmt { get; set; }
        public double RefundHandlingAmt { get; set; }
        public double RefundedAmt { get; set; }
        public string Remark { get; set; }
        public string DtlRemark { get; set; }
        public string Store { get; set; }
        public string IsPriority { get; set; }
        public string BatchUUID { get; set; }
        public string RefundBatchUUID { get; set; }
        public string RecStatus { get; set; }
        public long UpdBy { get; set; }
        public DateTime UpdDT { get; set; }
        public long AuthBy { get; set; }
        public double McAmt { get; set; }
        public string McType { get; set; }
        public string Mc { get; set; }
        public string McAgentCodeIn { get; set; }
        public string Bank { get; set; }
        public string Branch { get; set; }
        public string CardName { get; set; }
        public string CardHolder { get; set; }
        public string CardNo { get; set; }
        public string McAgentCode_Display { get; set; }
        public string McCName { get; set; }
        public string AgentCode_Display { get; set; }
        public string CName { get; set; }
        public string UpdByCName { get; set; }
        public string AuthByCName { get; set; }
    }
}
