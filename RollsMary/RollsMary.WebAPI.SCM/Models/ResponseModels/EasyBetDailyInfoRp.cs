using Newtonsoft.Json;
using RollsMary.Share.Helper;
using RollsMary.WebAPI.SCM.DataContext;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels {
    public class EasyBetDailyInfoRp : WebApiRpMsg {

        [JsonProperty(PropertyName = "dataList")]
        public List<EasyBetDailyInfoModel> wLst { get; set; }

        public EasyBetDailyInfoRp() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
        }
    }

    public class EasyBetDailyInfoModel {
        [JsonProperty(PropertyName = "memberSessionId")]
        public long wSessionID { get; set; }

        [JsonProperty(PropertyName = "memberUserId")]
        public string wCustCName { get; set; }

        [JsonProperty(PropertyName = "fxCd")]
        public string wCurrCode { get; set; }

        [JsonProperty(PropertyName = "betCnt")]
        public int wBetCnt { get; set; }

        [JsonProperty(PropertyName = "openBal")]
        public decimal? wCapitalSum { get; set; }

        [JsonProperty(PropertyName = "nRefPur")]
        public decimal? wRollingSum { get; set; }

        [JsonProperty(PropertyName = "winLoss")]
        public decimal? wWinLossSum { get; set; }

        [JsonProperty(PropertyName = "fundOutOpenBal")]
        public decimal? wWithdrawal_CapitalSum { get; set; }

        [JsonProperty(PropertyName = "fundOutWinLoss")]
        public decimal? wWithdrawal_WinSum { get; set; }

        [JsonProperty(PropertyName = "tableCredit")]
        public decimal? wTableCheckOutAmt { get; set; }

        [JsonProperty(PropertyName = "bPlayRatio")]
        public decimal? wBPlayRatio { get; set; }

        [JsonProperty(PropertyName = "bPlayRatioHold")]
        public decimal? wBplayRatioHold { get; set; }

        [JsonProperty(PropertyName = "isExited")]
        public int wIsExit { get; set; }
    }
}