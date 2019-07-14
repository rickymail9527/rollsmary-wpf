using System;
using System.Collections.Generic;
using System.ComponentModel;

namespace RollsMary.Share.Models.SUNERP_EX {
    public class GetRemittanceTranExchangeModel : INotifyPropertyChanged {



        public event PropertyChangedEventHandler PropertyChanged;

        public long RowID { get; set; }
        public string RefNo { get; set; }
        public string Location { get; set; }
        public int CompNo { get; set; }
        public string CageCodeIn { get; set; }
        public DateTime CrtTimestamp { get; set; }
        public string AgentCodeIn { get; set; }
        public string wAgentCodeIn { get { return AgentCodeIn; }  }
        public string TranType { get; set; }
        public string FromCurrCode { get; set; }
        public double Amt { get; set; }
        public double FxRate { get; set; }
        public double FxRateDiv { get; set; }
        public string ToCurrCode { get; set; }
        public double HandlingRate { get; set; }
        public double HandlingAmt { get; set; }
        public double TransferredAmt { get; set; }
        public string Remark { get; set; }
        public string McType { get; set; }
        public string Mc { get; set; }
        public string Store { get; set; }
        public string IsPriority { get; set; }
        public string RecStatus { get; set; }
        public long UpdBy { get; set; }
        public DateTime UpdDT { get; set; }
        public long AuthBy { get; set; }
        public string BatchUUID { get; set; }
        public long UpdByMap { get; set; }
        public DateTime UpdDTMap { get; set; }
        public long AuthByMap { get; set; }
        public string AgentCode_Display { get; set; }
        public string wAgentCode_Display { get { return AgentCode_Display; } }
        public string CName { get; set; }
        public string UpdByCName { get; set; }
        public string AuthByCName { get; set; }
        public string UpdByMapCName { get; set; }
        public string AuthByMapCName { get; set; }

        public string UpdByExchangeCName { get; set; }
        public string AuthByExchangeCName { get; set; }

        public DateTime CrtTimestampSync { get; set; }
        public string UUID { get; set; }
        public long UpdByExchange { get; set; }
        public DateTime UpdDtExchange { get; set; }
        public long AuthByExchange { get; set; }
        public string ResponseStatus { get; set; }
        public string RecStatusExchange { get; set; }

        public int RecordCount { get; set; }

    }
}
