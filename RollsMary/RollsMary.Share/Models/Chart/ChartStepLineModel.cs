using Newtonsoft.Json;

namespace RollsMary.Share.Models.Chart {
    public class ChartStepLineModel : ChartStepLineDisplayModel {
        /// <summary>
        /// Line Value
        /// </summary>
        public int wLineValue { get; set; }

        public string wGroupDisplay {
            get {
                ChartStepLineDisplayModel _display = new ChartStepLineDisplayModel() {
                    wGroupTypeCode = this.wGroupTypeCode
                };
                return JsonConvert.SerializeObject(_display);
            }
        }
    }
}
