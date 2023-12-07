using Newtonsoft.Json;

namespace RollsMary.Share.Models.Chart {
    /// <summary>
    /// 用于Pie Chart
    /// </summary>
    public class ChartPieModel : ChartPieDisplayModel {


        public string wGroupDisplay {
            get {
                ChartPieDisplayModel _display = new ChartPieDisplayModel() {
                    wPointName = this.wPointName,
                    wPointFirstName = this.wPointFirstName,
                    wPointSecondName = this.wPointSecondName,
                    wSubDesc = this.wSubDesc,
                    wLastDesc = this.wLastDesc,
                    wGroupTypeCode = this.wGroupTypeCode,
                    wGroupAgentList = this.wGroupAgentList
                };
                return JsonConvert.SerializeObject(_display);
            }

        }
        /// <summary>
        /// 百分比
        /// </summary>
        public decimal wPercent { get; set; }

    }
}
