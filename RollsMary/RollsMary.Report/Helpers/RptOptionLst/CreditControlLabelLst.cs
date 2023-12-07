using RollsMary.Base.Helpers;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {

    public class CreditControlLabelLst : OptionLstBase {
        public CreditControlLabelLst() {
            if (Options == null) {
                Options = new List<Option>();
                //Options.Add(new Option() { Key = "NON_ASSESS", Title = Lang.txtNon_Assess });
                //Options.Add(new Option() { Key = "STOPM", Title = Lang.txtStopM });
                //Options.Add(new Option() { Key = "REALLOCATE", Title = Lang.txtRealLocate });
                //Options.Add(new Option() { Key = "FAILSOLUTION", Title = Lang.wFailSolution });
                //Options.Add(new Option() { Key = "SUGGESTSTOPM", Title = Lang.txtSuggestStopM });
                //Options.Add(new Option() { Key = "INTERESTPROBLEM", Title = Lang.txtInterestProblem });
                //Options.Add(new Option() { Key = "DISCONNECT", Title = Lang.txtLostContact });
                //Options.Add(new Option() { Key = "BLACKLIST", Title = Lang.txtBlackListCase });
                //Options.Add(new Option() { Key = "MTHINTRELATE", Title = Lang.txtMthIntreLate });
                //Options.Add(new Option() { Key = "HOLDCOMM", Title = Lang.txtHoldComm });

                //Options.Add(new Option() { Key = "FOLLOWING", Title = Lang.txtFollowing });
                //Options.Add(new Option() { Key = "LATE", Title = Lang.txtLate });
                //Options.Add(new Option() { Key = "CHANGESOLUTION", Title = Lang.txtChangeSolution });
                //Options.Add(new Option() { Key = "FAILMEETING", Title = Lang.txtFailMeeting });
                //Options.Add(new Option() { Key = "COMMRTN", Title = Lang.txtCommRtn });

                if (SysInfo.mLookup.Count > 0 && Options.Count == 0) {
                    Options = Func.Get_ValueSource("CCCONTACTLABEL", false, 'N');
                }
            }
        }
    }
}