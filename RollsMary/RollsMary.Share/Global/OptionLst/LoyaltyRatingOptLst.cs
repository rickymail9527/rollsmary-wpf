using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class LoyaltyRatingOptLst {
        private static List<Option> _listShare = new List<Option>();
        private static List<Option> _listAgent = new List<Option>();
        private static List<Option> _listAll = new List<Option>();

        static LoyaltyRatingOptLst() {
            _listShare.Add(new Option() { Key = "SHARE_S", Title = Lang.txtLoyaltyRating_SHARE_S, wDescr = "A+" });
            _listShare.Add(new Option() { Key = "SHARE_A", Title = Lang.txtLoyaltyRating_SHARE_A, wDescr = "A" });
            _listShare.Add(new Option() { Key = "SHARE_B", Title = Lang.txtLoyaltyRating_SHARE_B, wDescr = "B" });
            _listShare.Add(new Option() { Key = "SHARE_C", Title = Lang.txtLoyaltyRating_SHARE_C, wDescr = "C" });

            _listAgent.Add(new Option() { Key = "AGENT_A", Title = Lang.txtLoyaltyRating_AGENT_A, wDescr = "A" });
            _listAgent.Add(new Option() { Key = "AGENT_B", Title = Lang.txtLoyaltyRating_AGENT_B, wDescr = "B" });
            _listAgent.Add(new Option() { Key = "AGENT_C", Title = Lang.txtLoyaltyRating_AGENT_C, wDescr = "C" });
            _listAll.Add(new Option() { Key = "SHARE_S", Title = Lang.txtLoyaltyRating_SHARE_S, wDescr = "A+" });
            _listAll.Add(new Option() { Key = "SHARE_A", Title = Lang.txtLoyaltyRating_SHARE_A, wDescr = "A" });
            _listAll.Add(new Option() { Key = "SHARE_B", Title = Lang.txtLoyaltyRating_SHARE_B, wDescr = "B" });
            _listAll.Add(new Option() { Key = "SHARE_C", Title = Lang.txtLoyaltyRating_SHARE_C, wDescr = "C" });
            _listAll.Add(new Option() { Key = "AGENT_A", Title = Lang.txtLoyaltyRating_AGENT_A, wDescr = "A" });
            _listAll.Add(new Option() { Key = "AGENT_B", Title = Lang.txtLoyaltyRating_AGENT_B, wDescr = "B" });
            _listAll.Add(new Option() { Key = "AGENT_C", Title = Lang.txtLoyaltyRating_AGENT_C, wDescr = "C" });
        }

        public static List<Option> ShareOptions {
            get {
                return _listShare;
            }
        }
        public static List<Option> AgentOptions {
            get {

                return _listAgent;
            }
        }


        public static List<Option> Options {
            get {
                return _listAll;
            }
        }
    }
}
