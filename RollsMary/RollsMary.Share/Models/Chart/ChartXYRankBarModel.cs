using Newtonsoft.Json;

namespace RollsMary.Share.Models.Chart {
    public class ChartXYRankBarModel : ChartXYRankBarDisplayModel {
        public decimal wBarValue { get; set; }

        public string wGroupDisplay {
            get {
                ChartXYRankBarDisplayModel _display = new ChartXYRankBarDisplayModel {
                    wRankDisplay = this.wRankDisplay,
                    wRank = this.wRank,
                    wToolTipLine1 = this.wToolTipLine1,
                    wToolTipLine2 = this.wToolTipLine2,
                    wGroupTypeCode = this.wGroupTypeCode,
                    wShowShare = this.wShowShare,
                    wShowMarketLevelType = this.wShowMarketLevelType
                };
                return JsonConvert.SerializeObject(_display);
            }
        }


        public string wBarColorKey { get; set; }



    }
}
