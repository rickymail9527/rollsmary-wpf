using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Media;

namespace RollsMary.Base.ViewModel.Popup {

    /// <summary>
    /// This class contains properties that a View can data bind to.
    /// <para>
    /// See http://www.galasoft.ch/mvvm
    /// </para>
    /// </summary>
    public class PopupMessageQRCodeV2ViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupMessageQRCodeViewModel>(TypeKey);

        }

        protected RelayCommand __SubmitCommand;

        protected RelayCommand __CancelCommand;

        /// <summary>
        /// Initializes a new instance of the PopupMessageQRCodeViewModel class.
        /// </summary>
        public PopupMessageQRCodeV2ViewModel() {

            FunctionCd = "Pop_Dialog_Message";
        }

        private PopupMessageQRCodeItemViewModel _QRCodeItemVM;
        public PopupMessageQRCodeItemViewModel QRCodeItemVM {
            get {
                if (_QRCodeItemVM == null) {
                    _QRCodeItemVM = new PopupMessageQRCodeItemViewModel();
                }
                return _QRCodeItemVM;
            }
        }

        public override void Preload() {
            wErrMsg = ((MessageModel)ParamIn).pMessage;
            wErrType = ((MessageModel)ParamIn).bType;
            Share.Models.SUNAppQRCodeModel _res = (Share.Models.SUNAppQRCodeModel)((MessageModel)ParamIn).bData;
            Share.Models.SUNAppQRCodeDtlModel _resDtl = _res.services.ToList().FirstOrDefault();

            QRCodeItemVM.QRCodeDtlList = new ObservableCollection<SUNAppQRCodeDtlModel>();
            QRCodeItemVM.QRCodeDtlList = new ObservableCollection<Share.Models.SUNAppQRCodeDtlModel>(_res.services);
            wAgentCode = _resDtl.agentCode;
            wCName = _resDtl.agentName;
            wSysCName = _resDtl.agentSysName;
            wAuthorName = _resDtl.authorName;

            //wServiceTypeName = _res.serviceTypeName;
            //wAmount = _res.amount ?? 0;
            //wCurrCode = _res.currencyCode;
            //wRemark = _res.remarks;


            base.Preload();
        }

        #region RelayCommand

        public RelayCommand SubmitCommand {
            get {
                return __SubmitCommand ??
                       (__SubmitCommand =
                           new RelayCommand(() => OnSubmitCommand())
                       );
            }
        }

        public RelayCommand CancelCommand {
            get {
                return __CancelCommand ??
                       (__CancelCommand =
                           new RelayCommand(() => PopupClose(false))
                       );
            }
        }

        #endregion RelayCommand

        #region Binding



        protected string __wErrType = "";
        public string wErrType {
            get { return __wErrType; }
            private set {
                Set(() => wErrType, ref __wErrType, value);

                RaisePropertyChanged("VisMissingAgent");
                RaisePropertyChanged("VisWrongAgentName");
                RaisePropertyChanged("VisWrongAgentMsg");
                RaisePropertyChanged("VisBtn");
                RaisePropertyChanged("VisHeaderMsg");

            }
        }

        protected string __wErrMsg = "";
        public string wErrMsg { get { return __wErrMsg; } private set { Set(() => wErrMsg, ref __wErrMsg, value); } }

        protected string __wAgentCode = "";
        public string wAgentCode { get { return __wAgentCode; } private set { Set(() => wAgentCode, ref __wAgentCode, value); } }

        protected string __wCName = "";
        public string wCName { get { return __wCName; } private set { Set(() => wCName, ref __wCName, value); } }

        protected string __wSysCName = "";
        public string wSysCName { get { return __wSysCName; } private set { Set(() => wSysCName, ref __wSysCName, value); } }

        protected string __wAuthorName = "";
        public string wAuthorName { get { return __wAuthorName; } private set { Set(() => wAuthorName, ref __wAuthorName, value); } }

        protected string __wServiceTypeName = "";
        public string wServiceTypeName { get { return __wServiceTypeName; } private set { Set(() => wServiceTypeName, ref __wServiceTypeName, value); } }

        protected decimal __wAmount = 0;
        public decimal wAmount { get { return __wAmount; } private set { Set(() => wAmount, ref __wAmount, value); } }
        protected string __wCurrCode = "";
        public string wCurrCode { get { return __wCurrCode; } private set { Set(() => wCurrCode, ref __wCurrCode, value); } }
        protected string __wRemark = "";
        public string wRemark { get { return __wRemark; } private set { Set(() => wRemark, ref __wRemark, value); } }


        public bool VisMissingAgent {
            get { return wErrType == "MISSING_AGENT"; }
        }

        public bool VisWrongAgentName {
            get { return wErrType == "WRONG_CNAME"; }
        }

        public bool VisWrongAgentMsg {
            get { return wErrType != ""; }
        }
        public bool VisHeaderMsg {
            get { return wErrType == ""; }
        }

        public bool VisBtn {
            get { return wErrType == "" || wErrType == "WRONG_CNAME"; }
        }

        public void OnSubmitCommand() {

            Set_FunctionEvent("SKIP_AUTH", (wErrType == "" ? "Y" : "N"), typeof(string));

            Check_ActionCodeProcess("QRCODE", new Share.Models.ModelBase(), "PITREQUESTLST");
            
        }
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pFunctionCd == "PITREQUESTLST" && pActionType == "QRCODE") {
                if ((base.UpdateUserRid ?? 0) == 0) {
                    ShowMessage(DialogType.Error, Lang.global_msgEmptyUsr);
                    OnSubmitCommand();
                } else {
                    ParamOut = new ModelBase() { bRowID = base.UpdateUserRid ?? 0, bFunctionCd = "PITQRCODE" };
                    PopupClose(true);
                }
            }
        }


        #endregion





    }
}