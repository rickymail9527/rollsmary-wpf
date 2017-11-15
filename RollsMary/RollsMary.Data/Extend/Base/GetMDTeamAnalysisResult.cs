using RollsMary.Share.Global.Constants;
using System.Linq;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.BaseContext {
    public partial class GetMDTeamAnalysisResult {
        private decimal _wRecWidth = 0;
        private string _wRecColor = "#4d5260";
        private string _wRankImage = "";
        private string _wGoalPercent_TargetLeft = "0%";

        [DataMember]
        public decimal wRecWidth {
            get {

                if ((wGoalPercent ?? 0) >= 160) wRecWidth = 200;
                else if ((wGoalPercent ?? 0) != 0) wRecWidth = 200 * (wGoalPercent ?? 0) / 160;
                return _wRecWidth;
            }
            set { _wRecWidth = value; }
        }

        public string wRecColor {
            get {

                if ((wGoalPercent ?? 0) >= 100) _wRecColor = "#17b498";
                else if ((wGoalPercent ?? 0) < 100) _wRecColor = "#f05050";

                return _wRecColor;
            }
            set { _wRecColor = value; }
        }

        public string wGoalPercent_TargetLeft {
            get {

                _wGoalPercent_TargetLeft = (wGoalPercent ?? 0 - 100).ToString(ConstantString.STR_PERCENT_FORMAT_SHORT);

                return _wGoalPercent_TargetLeft;
            }
            set { _wGoalPercent_TargetLeft = value; }
        }



        public string wRankImage {
            get {

                if (wCurrentRank > wLastMthRank) _wRankImage = Share.Global.OptionLst.AgentLevelStatusOptLst.Options.Where(x => x.Key == "U").FirstOrDefault().Title;
                else if (wCurrentRank < wLastMthRank) _wRankImage = Share.Global.OptionLst.AgentLevelStatusOptLst.Options.Where(x => x.Key == "D").FirstOrDefault().Title;
                else _wRankImage = Share.Global.OptionLst.AgentLevelStatusOptLst.Options.Where(x => x.Key == "E").FirstOrDefault().Title;

                return _wRankImage;
            }
            set { _wRankImage = value; }
        }


    }
}
