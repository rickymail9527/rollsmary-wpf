using Newtonsoft.Json;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels.V4 {
    public class SyncGameHistRp {

    }

    public class SyncGameHistModel {
        [JsonProperty(PropertyName = "rollsmaryRID")]
        public long RowID { get; set; }
    }

    public class SetTelebetGameHistModel {
        public string ZoneCd { get; set; }

        public long AdmissionID { get; set; }

        public string TranTypeCd { get; set; }
        //2023-07-21 Osborn add, 雙錢包需要的遊戲類型, e.g. BA, NN
        public string wGameType { get; set; }
        //Using string, in case there is any timezone problem, make sure it is UTC+8
        public string TranDateTime { get; set; }

        public decimal BetAmt { get; set; }

        public string BetResult { get; set; }

        public decimal WinlossAmt { get; set; }
        public decimal CashChipAmt { get; set; }

        public decimal CashChipBalBfAmt { get; set; }

        public decimal CashChipBalAmt { get; set; }

        public decimal NNChipAmt { get; set; }

        public decimal NNChipBalBfAmt { get; set; }

        public decimal NNChipBalAmt { get; set; }

        public int SwitchZoneCount { get; set; }

        public long ImportRID { get; set; }

        public long FundInRID { get; set; }

        public char HasSeat { get; set; }

        public long UpdBy { get; set; }

        public string RecordState { get; set; }
    }

}