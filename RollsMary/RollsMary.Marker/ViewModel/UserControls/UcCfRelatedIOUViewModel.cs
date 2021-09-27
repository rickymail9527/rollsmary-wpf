using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marker.MarkerService;
using RollsMary.Marker.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Marker.ViewModel.UserControls {
    public class UcCfRelatedIOUViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcCfRelatedIOUViewModel>(TypeKey);
        }

        private MarkerRepository _repository = new MarkerRepository();
        public override void Set_ViewModel() {
            base.Set_ViewModel();
        }

        public UcCfRelatedIOUViewModel() {
            UcAgentCdVM = new UcAgentViewModel(this.FunctionCd);
            UcAgentCdVM.PropertyChanged += UcAgentCdVM_PropertyChanged;
            UcAgentCdVM.GetAgentCommand.Execute(null);
            LoadData();
        }

        #region Set
        //外部調用的時候需要給Mode其賦值
        private string _Mode = "IOU";
        public string Mode {
            get { return _Mode; }
            set {
                Set(() => Mode, ref _Mode, value);
                //RaisePropertyChanged("ISTxtIOUVisibility");
                //RaisePropertyChanged("ISTxtSIOUVisibility");
            }
        }
        #endregion

        #region getters and setters
        private UcPagerViewModel _UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        //private UcPagerViewModel _UcPagerVMSIOU;
        //public UcPagerViewModel UcPagerVMSIOU {
        //    get {
        //        if (_UcPagerVMSIOU == null) {
        //            _UcPagerVMSIOU = new UcPagerViewModel();
        //            _UcPagerVMSIOU.PropertyChanged += _UcPagerVM_PropertyChanged;
        //        }
        //        return _UcPagerVMSIOU;
        //    }
        //}

        private UcAgentViewModel __ucAgentCdVM;
        public UcAgentViewModel UcAgentCdVM {
            get { return __ucAgentCdVM; }
            set { Set(() => UcAgentCdVM, ref __ucAgentCdVM, value); }
        }

        private bool _IsChecked = true;
        public bool IsChecked {
            get { return _IsChecked; }
            set { Set(() => IsChecked, ref _IsChecked, value); }
        }

        private string _TxtRefNo;
        public string TxtRefNo {
            get { return _TxtRefNo; }
            set {
                Set(() => TxtRefNo, ref _TxtRefNo, value);
                //LoadData();
                _UcPagerVM.PageNum = 1;
            }
        }

        public Visibility ISTxtIOUVisibility {
            get {
                if (Mode == "IOU") {
                    return Visibility.Visible;
                }
                return Visibility.Collapsed;
            }
        }

        public Visibility ISTxtSIOUVisibility {
            get {
                if (Mode == "SIOU") {
                    return Visibility.Visible;
                }
                return Visibility.Collapsed;
            }
        }

        private ObservableCollection<GetSPOrIOUTranForRelationResult> _SPOrIOUTranForRelationResult;
        public ObservableCollection<GetSPOrIOUTranForRelationResult> SPOrIOUTranForRelationResult {
            get { return _SPOrIOUTranForRelationResult; }
            set { Set(() => SPOrIOUTranForRelationResult, ref _SPOrIOUTranForRelationResult, value); }
        }
        #endregion

        #region Command
        private ICommand _ChangeCommand;
        public ICommand ChangeCommand {
            get { return _ChangeCommand ?? (_ChangeCommand = new RelayCommand(ResetUcPagerVM)); }
        }
        #endregion

        #region function
        private async void LoadData() {
            if (Mode == "IOU") {
                //call sp GetVwIOUTranForRelation
                // if (UcAgentCdVM.wAgentCodeIn != null) {
                IsBusy = true;
                GetSPOrIOUTranForRelationRt _rt = new GetSPOrIOUTranForRelationRt() { };
                _rt.bPageNum = UcPagerVM.PageNum;
                _rt.bPageSize = UcPagerVM.PageSize;
                _rt.pAgentCodeIn = UcAgentCdVM.wAgentCodeIn;
                _rt.pRefNo = TxtRefNo;
                if (IsChecked == false)
                    _rt.pStatus = 'O';
                else
                    _rt.pStatus = null;
                _rt.pTranType = "O";
                _rt.pType = "Y";
                _rt.pMode = Mode;

                GetSPOrIOUTranForRelationRp _c = await _repository.GetSPOrIOUTranForRelation(_rt);
                if (_c.msg == "OK") {
                    if (_c.wRecordCount > 0) {
                        SPOrIOUTranForRelationResult = new ObservableCollection<GetSPOrIOUTranForRelationResult>(_c.wLst);
                        _UcPagerVM.RecordCount = SPOrIOUTranForRelationResult.Select(s => s.wCnt).FirstOrDefault() ?? 0;
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (SPOrIOUTranForRelationResult != null) {
                            SPOrIOUTranForRelationResult.Clear();
                        }
                        // ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                }

                IsBusy = false;
                //}

            } else if (Mode == "SIOU") {
                //call sp GetVwSpecialIOUTran
                // if (UcAgentCdVM.wAgentCodeIn != null) {
                IsBusy = true;
                GetSPOrIOUTranForRelationRt _rt = new GetSPOrIOUTranForRelationRt() { };
                _rt.bPageNum = UcPagerVM.PageNum;
                _rt.bPageSize = UcPagerVM.PageSize;
                _rt.pAgentCodeIn = UcAgentCdVM.wAgentCodeIn;
                _rt.pRefNo = TxtRefNo;
                if (IsChecked == false)
                    _rt.pStatus = 'O';
                else
                    _rt.pStatus = null;
                _rt.pTranType = "O";
                _rt.pMode = Mode;

                GetSPOrIOUTranForRelationRp _c = await _repository.GetSPOrIOUTranForRelation(_rt);
                if (_c.msg == "OK") {
                    if (_c.wRecordCount > 0) {
                        SPOrIOUTranForRelationResult = new ObservableCollection<GetSPOrIOUTranForRelationResult>(_c.wLst);
                        _UcPagerVM.RecordCount = SPOrIOUTranForRelationResult.Select(s => s.wCnt).FirstOrDefault() ?? 0;
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (SPOrIOUTranForRelationResult != null) {
                            SPOrIOUTranForRelationResult.Clear();
                        }
                        // ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                }

                IsBusy = false;
                //}
            }
        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    LoadData();
                    break;
            }
        }

        void UcAgentCdVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (UcAgentCdVM.AgentData != null) {
                switch (e.PropertyName) {
                    case "AgentData":
                        //LoadData();
                        _UcPagerVM.PageNum = 1;
                        break;
                    default:
                        break;
                }
            }
        }

        private void ResetUcPagerVM() {
            _UcPagerVM.PageNum = 1;
        }
        #endregion
    }
}
