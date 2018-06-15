

using RollsMary.Share.Models;

namespace RollsMary.DataTests.RequestModels {
    public class GetRptMDWinLossMthDtlRt : BaseRt {
        //pAgentCodeIn需要有value
        private string _pAgentCodeIn = "4000029818";
        public string pAgentCodeIn {
            get { return _pAgentCodeIn; }
            set { _pAgentCodeIn = value; }
        }
        public string pShowSubLevel { get; set; }
        public string pLocation { get; set; }




    }
}
