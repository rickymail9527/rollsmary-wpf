using Newtonsoft.Json;
using RollsMary.Share.Helper;

namespace RollsMary.WebAPI.SCM.Models.ResponseModels {
    public class SyncGameHistRp : WebApiRpMsg {

        private SyncGameHistModel _wData = new SyncGameHistModel();
        [JsonProperty(PropertyName = "data")]
        public SyncGameHistModel wData { get { return _wData; } set { _wData = value; } }

        public SyncGameHistRp() {
            this.Reset();
        }

        public override void Reset() {
            base.Reset();
        }
    }

    public class SyncGameHistModel {
        [JsonProperty(PropertyName = "rollsmaryRID")]
        public long RowID { get; set; }
    }
}