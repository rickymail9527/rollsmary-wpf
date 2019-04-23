using GalaSoft.MvvmLight.Messaging;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Core.Service;



namespace RollsMary.Core.ViewModel {

    public class TraceRemarkViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Search Panel Binding
        private ICoreRepository __repository;

        public override void Cleanup() {
            Messenger.Default.Unregister(this);
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TraceRemarkViewModel>(TypeKey);
        }


        protected RelayCommand __SubmitCommand;
        protected RelayCommand __CancelCommand;

        /// <summary>
        /// Initializes a new instance of the PopupActionByViewModel class.
        /// </summary>
        public TraceRemarkViewModel(ICoreRepository pRepository) {
            __repository = pRepository;
        }

        public override void Preload() {
            //if (IsPopup) {
            //    ParamOut = ParamIn;
            //}
            base.Preload();
            wTraceID = RollsMary.Share.Global.Variable.TraceID;
            wTraceRemark = RollsMary.Share.Global.Variable.TraceRemark;
        }

        public string _wTraceID;

        public string wTraceID {
            get { return _wTraceID; }
            set {
                Set(() => wTraceID, ref _wTraceID, value);
            }
        }

        private string _wTraceRemark;

        public string wTraceRemark {
            get { return _wTraceRemark; }
            set {
                Set(() => wTraceRemark, ref _wTraceRemark, value);
            }
        }

        #region RelayCommand

        public RelayCommand SubmitCommand {
            get {
                return __SubmitCommand ??
                       (__SubmitCommand =
                           new RelayCommand(() => Set_TraceInfo())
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

        #region Execute

        private void Set_TraceInfo() {
            RollsMary.Share.Global.Variable.TraceRemark = wTraceRemark;
            PopupClose(true);
        }

        #endregion Execute


    }
}

