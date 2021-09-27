using System;
using System.Collections.Generic;

namespace RollsMary.Share.Models.SUNERP_EX {
    public class GetRptRemittanceTranCageModel {

        public long RowID { get; set; }
        public int CompNo { get; set; }
        public string CageCodeIn { get; set; }
        public string BatchUUID { get; set; }
        public DateTime CrtTimestamp { get; set; }
        public string UUID { get; set; }
        public long? ExchangeUpdBy { get; set; }
        public DateTime ExchangeUpdDT { get; set; }
        public long? ExchangeAuthBy { get; set; }
        public string ExchangeRecStatus { get; set; }
        public int RemittanceRecStatus { get; set; }
        public string AgentCodeIn { get; set; }
        public string Store { get; set; }
        public string RefNo { get; set; }
        public string ToCurrCode { get; set; }
        public string TranType { get; set; }
        public string TranTypeRecStatus { get; set; }
        public double Amt { get; set; }
        public long? UpdBy { get; set; }
        public long? AuthBy { get; set; }

        public string AgentCode_Display { get; set; }
        public string CName { get; set; }
        public string UpdByCName { get; set; }
        public string AuthByCName { get; set; }
        public string ExchangeUpdByCName { get; set; }
        public string ExchangeAuthByCName { get; set; }
         
        public string CageCName { get; set; }
    }
}
