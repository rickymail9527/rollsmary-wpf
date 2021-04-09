using System;
namespace RollsMary.Store.StoreService {

    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public partial class GetRollingApplication_ByAgentCodeInResult {

        public string DisplayRefNo {
            get {
                string _DisplayRefNo = "";

                switch (MainType) {
                    case "ONETIME_WITHDRAW":
                    case "ONETIME_TRANSFER":
                    case "ONETIME_RTN_OTHERS_IOU":
                    case "ONETIME_ROLLING":
                        _DisplayRefNo = string.Concat(RefNo," (", (AppliedAmt / 10000).ToString(Share.Global.Constants.ConstantString.STR_AMT_FORMAT), Share.Resources.Lang.tenk, CurrCode, ")");
                        break;
                    case "PERIOD_ROLLING":
                        _DisplayRefNo = string.Concat(RefNo, " (", 
                            ((DateTime)StartDateTime).ToString(Share.Global.Constants.ConstantString.STR_DATEMINUTE), "-",
                            EndDateTime == null ? " 不限 " : ((DateTime)EndDateTime).ToString(Share.Global.Constants.ConstantString.STR_DATEMINUTE)
                            , ")");
                        break;
                    case "ONETOONE_CH_PROGRAM":
                        _DisplayRefNo = string.Concat(RefNo, " ( Program "
                            , ProgramName
                            , (AppliedAmt / 10000).ToString(Share.Global.Constants.ConstantString.STR_AMT_FORMAT)
                            , Share.Resources.Lang.tenk, CurrCode
                            , " 上限提取金額 "
                            , ((AppliedAmt / 2) / 10000).ToString(Share.Global.Constants.ConstantString.STR_AMT_FORMAT)
                            , Share.Resources.Lang.tenk, CurrCode, ")");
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