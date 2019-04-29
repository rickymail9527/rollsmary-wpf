using Newtonsoft.Json;

namespace RollsMary.Share.Models.Chart {
    /// <summary>
    /// 用于Bar的顯示
    /// </summary>
    public class ChartXYBarModel : ChartXYBarDisplayModel {
        /// <summary>
        /// Bar的值，這個決定Bar的長度
        /// </summary>
        public int wBarValue { get; set; }

        public string wGroupDisplay {
            get {
                ChartXYBarDisplayModel _display = new ChartXYBarDisplayModel {
                    wBarDesc = this.wBarDesc,
                    wArgumentDesc = this.wArgumentDesc,
                    wGroupTypeCode = this.wGroupTypeCode,
                    wGroupAgentList = this.wGroupAgentList,
                };
                return JsonConvert.SerializeObject(_display);
            }
        }
    }
}
