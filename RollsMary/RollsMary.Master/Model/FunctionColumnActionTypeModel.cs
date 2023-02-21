using GalaSoft.MvvmLight;
using RollsMary.Share;
using RollsMary.Share.Global;

namespace RollsMary.Master.Model {
    public class FunctionColumnActionTypeModel : ObservableObject {
        private string _wActionType;
        public string wActionType {
            get { return _wActionType; }
            set { Set(() => wActionType, ref _wActionType, value); }
        }

        public string wActionTypeLang {
            get { return string.Format("action_{0}_type", _wActionType); }
        }

        public string wActionTypeLangDesc {
            get { return Utils.GetLangByKey(wActionTypeLang); }
        }

        public string wParentCodeDesc {

            get {
                if (string.IsNullOrEmpty(wParentCd as string)) return wParentCd;
                //type***_Core
                string _langStr = Func.GetFunctionCodeLang(wParentCd);

                return _langStr;
            }
        }

        public string wToolTip {
            get {
                string _actionDesc = Utils.GetLangByKey(wActionTypeLang);
                string _codeDesc = wParentCodeDesc;
                return string.Format("{0}--{1}", _actionDesc, _codeDesc);
            }
        }

        private bool _wIsChecked;
        public bool wIsChecked {
            get { return _wIsChecked; }
            set {
                Set(() => wIsChecked, ref _wIsChecked, value);
                RaisePropertyChanged("wActionRefNum");
            }
        }

        private bool _wIsShow;

        public bool wIsShow {
            get { return _wIsShow; }
            set { Set(() => wIsShow, ref _wIsShow, value); }
        }


        private string _wParentCd;
        /// <summary>
        /// = FunctionRow.wFunctionCd
        /// </summary>
        public string wParentCd {
            get { return _wParentCd; }
            set { Set(() => wParentCd, ref _wParentCd, value); }
        }
        /// <summary>
        /// =FunctionRow.wParentCd 
        /// </summary>
        public string wFunctionParentCd { get; set; }

        public int wActionRefNum {
            get { return _wDbActionRefNum + ((wIsChecked == true) ? 1 : 0); }
        }

        private int _wDbActionRefNum = 0;

        public int wDbActionRefNum {
            get { return _wDbActionRefNum; }
            set {
                Set(() => wDbActionRefNum, ref _wDbActionRefNum, value);
                RaisePropertyChanged("wActionRefNum");
                RaisePropertyChanged("wActionRefNumStr");
            }
        }

        public string wActionRefNumStr {
            get {
                return string.Format("({0})", wActionRefNum);
            }
        }


    }
}
