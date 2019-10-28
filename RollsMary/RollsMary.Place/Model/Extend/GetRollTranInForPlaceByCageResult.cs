using System.Runtime.Serialization;
using System.Windows.Media;

namespace RollsMary.Place.PlaceService {
    public partial class GetRollTranInForPlaceByCageResult {

        public bool wShowCompanyGroup {
            get {
                if ((wIsGrpFirst ?? ' ') == 'Y' && (wIsCageFirst ?? ' ') == 'Y')
                    return true;
                else
                    return false;
            }
        }

        public bool wShowCage {
            get {
                if ((wIsGrpFirst ?? ' ') == 'N' && (wIsCageFirst ?? ' ') == 'Y')
                    return true;
                else
                    return false;
            }
        }

        public string wAgentCardCode {
            get {
                return string.Format("{0}{1}", wAgentCode_Display, wCardCode);
            }
        }

        public string wIsSmsEnabled {
            get {
                string _rtn = "N";
                if (wStatus_Place == 'C' && wStatus == 'C' && (wStatus_SMS == null || wStatus_SMS == '\0')) {
                    _rtn = "Y";
                }
                return _rtn;
            }
            set { }
        }




        //private bool __wIsCustomerExist = false;
        //public bool wIsCustomerExist {
        //    get { return __wIsCustomerExist; }
        //    set { __wIsCustomerExist = value; RaisePropertyChanged("wIsCustomerExist"); }
        //}
    }
}
