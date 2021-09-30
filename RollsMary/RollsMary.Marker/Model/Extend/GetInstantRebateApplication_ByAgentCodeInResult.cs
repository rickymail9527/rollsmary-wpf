using System;
namespace RollsMary.Marker.MarkerService {

    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public partial class GetInstantRebateApplication_ByAgentCodeInResult {

        public string DisplayRefNo {
            get {
                string _DisplayRefNo = "";

                switch (MainType) {
                    case "QUICK_IOU":
                        _DisplayRefNo = string.Concat(RefNo," (", (AppliedAmt / 10000).ToString(Share.Global.Constants.ConstantString.STR_AMT_FORMAT), Share.Resources.Lang.tenk, CurrCode, ")");
                        break;
                    default:
                        _DisplayRefNo = RefNo;
                        break;
                }
                return _DisplayRefNo;
            }
        }

    }
}