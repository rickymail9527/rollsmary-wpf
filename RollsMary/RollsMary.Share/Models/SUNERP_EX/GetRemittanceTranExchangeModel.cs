using System;
using System.ComponentModel;

namespace RollsMary.Share.Models.SUNERP_EX {
    public class GetRemittanceTranExchangeModel : INotifyPropertyChanged {



        public event PropertyChangedEventHandler PropertyChanged;

        public long RowID { get; set; }
        public string RefNo { get; set; }
        public string Location { get; set; }
        public int CompNo { get; set; }
        public string CageCodeIn { get; set; }
        public DateTime RemittanceDate { get; set; }
        public DateTime CrtTimestamp { get; set; }
        public string AgentCodeIn { get; set; }
        public string wAgentCodeIn { get { return AgentCodeIn; } }
        public string TranType { get; set; }
        public string TranTypeRecStatus {
            get {
                return TranType + RecStatus;
            }
        }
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


        public double DisplayAmt {
            get {
                return RecStatus == 3 ? Amt : RefundAmt;
                ;
            }
        }
        public double DisplayHandlingAmt {
            get {
                return RecStatus == 3 ? HandlingAmt : RefundHandlingAmt;
                ;
            }
        }
        public double DisplayTranAmt {
            get {
                return RecStatus == 3 ? TransferredAmt : RefundedAmt;
                ;
            }
        }


        public string Remark { get; set; }
        public string DtlRemark { get; set; }
        public string ToCageRemark { get; set; }
        public string Store { get; set; }
        public string IsPriority { get; set; }
        public int RecStatus { get; set; }
        public long UpdBy { get; set; }
        public DateTime UpdDT { get; set; }
        public long AuthBy { get; set; }
        public string IsCrossStoreCard { get; set; }
        public double CrossStoreCardFxRate { get; set; }
        public string CrossStoreCardCode { get { return IsCrossStoreCard == "Y" ? "人3" : ""; } }
        public string BatchUUID { get; set; }
        public string RefundBatchUUID { get; set; }


        public string AgentCode_Display { get; set; }
        public string wAgentCode_Display { get { return AgentCode_Display; } }
        public string CName { get; set; }
        public string UpdByCName { get; set; }
        public string AuthByCName { get; set; }

        public string UpdByExchangeCName { get; set; }
        public string AuthByExchangeCName { get; set; }
        public string ReservedByCName { get; set; }

        public long BatchRowID { get; set; }
        public DateTime CrtTimestampSync { get; set; }
        public string UUID { get; set; }
        public long? UpdByExchange { get; set; }
        public DateTime UpdDtExchange { get; set; }
        public long? AuthByExchange { get; set; }

        public string ResponseStatus { get; set; }
        public string RecStatusExchange { get; set; }

        public string CancelRemark { get; set; }

        public int RecordCount { get; set; }

        public char WithStore { get; set; }

        public string FmAgentCodeIn { get; set; }
        public string FmAgentCode_Display { get; set; }
        public string FmCName { get; set; }
        public string ToAgentCodeIn { get; set; }
        public string ToAgentCode_Display { get; set; }
        public string ToCName { get; set; }
    }
}
