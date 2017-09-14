using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.EMI.EMIService;
using RollsMary.EMI.Service;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading;
using System.Windows;

namespace RollsMary.EMI.ViewModel.Popup {
    public class UsrPreviewDepositWithdrawViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UsrPreviewDepositWithdrawViewModel>(TypeKey);
        }

        private IEMIRepository __repository;

        public UsrPreviewDepositWithdrawViewModel(IEMIRepository pRepository) { __repository = pRepository; }

        public override void Set_ViewModel() {

            FunctionCd = ViewModelCode.USRCAPITALDEPOWITH;
            ModuleTitle = Lang.txtUsrCapitalTran;
            TitleName = Lang.txtUsrCapitalTran;

            base.Set_ViewModel();
        }

        public override void Preload() {
            List<SetTransferCentreResult> _tmpLst = new List<SetTransferCentreResult>();

            if (ParamIn.bFunctionCd == "USRCAPITALTRANDTL") {
                var _rt = ParamIn.bData as SetUsrCapitalRt;
                _rt.pTryRun = 'Y';
                SetUsrCapitalRp _u = __repository.SetUsrCapital(_rt);

                _tmpLst = new List<SetTransferCentreResult>();

                if (_u.ErrCode == 0) {
                    _u.wLst.ToList().ForEach(e => _tmpLst.Add(e.CastWithPropertyNames<SetTransferCentreResult>()));
                    var _tn = _tmpLst.First().wTransferName;

                    TransferResult_org = new ObservableCollection<SetTransferCentreResult>(_tmpLst);
                    IsShowInternalTran = false;

                } else {
                    ShowMessage(DialogType.Error, _u.msg);

                    Application.Current.Dispatcher.BeginInvoke(System.Windows.Threading.DispatcherPriority.Loaded, (ThreadStart)delegate () { Run_CloseCommand(false); });

                }
            } else if (ParamIn.bFunctionCd == "USRCHIPTRANWITHDRAW") {
                var _rt = ParamIn.bData as SetUsrChipTranWithdrawRt;
                _rt.pTryRun = 'Y';
                SetUsrChipTranWithdrawRp _u = __repository.SetUsrChipTranWithdraw(_rt);

                _tmpLst = new List<SetTransferCentreResult>();

                if (_u.ErrCode == 0) {
                    _u.wLst.ToList().ForEach(e => _tmpLst.Add(e.CastWithPropertyNames<SetTransferCentreResult>()));

                    TransferResult_org = new ObservableCollection<SetTransferCentreResult>(_tmpLst);
                    IsShowInternalTran = false;

                } else {
                    ShowMessage(DialogType.Error, _u.msg);

                    Application.Current.Dispatcher.BeginInvoke(System.Windows.Threading.DispatcherPriority.Loaded, (ThreadStart)delegate () { Run_CloseCommand(false); });

                }
            } else if (ParamIn.bFunctionCd == "USRCHIPTRANDTL") {
                var _rt = ParamIn.bData as SetUsrChipTranEditRt;
                _rt.pTryRun = 'Y';
                SetUsrChipTranEditRp _u = __repository.SetUsrChipTranEdit(_rt);

                _tmpLst = new List<SetTransferCentreResult>();

                if (_u.ErrCode == 0) {
                    _u.wLst.ToList().ForEach(e => _tmpLst.Add(e.CastWithPropertyNames<SetTransferCentreResult>()));

                    TransferResult_org = new ObservableCollection<SetTransferCentreResult>(_tmpLst);
                    IsShowInternalTran = false;

                } else {
                    ShowMessage(DialogType.Error, _u.msg);

                    Application.Current.Dispatcher.BeginInvoke(System.Windows.Threading.DispatcherPriority.Loaded, (ThreadStart)delegate () { Run_CloseCommand(false); });

                }
            }

            VisShowInternalTran = _tmpLst.Where(m => m.wIsInternalTran == 'Y' && m.wTransferTranType != "CHECK").Any() ? Visibility.Visible : Visibility.Collapsed;

            base.Preload();
        }

        private bool __isBusy1;
        public bool IsBusy1 { get { return __isBusy1; } set { Set(() => IsBusy1, ref __isBusy1, value); } }

        private ObservableCollection<SetTransferCentreResult> _TransferResult_org;
        public ObservableCollection<SetTransferCentreResult> TransferResult_org {
            get { return _TransferResult_org; }
            set { Set(() => TransferResult_org, ref _TransferResult_org, value); }
        }

        private ObservableCollection<SetTransferCentreResult> _TransferResult;
        public ObservableCollection<SetTransferCentreResult> TransferResult {
            get { return _TransferResult; }
            set { Set(() => TransferResult, ref _TransferResult, value); }
        }

        private bool _IsShowInternalTran;

        public bool IsShowInternalTran {
            get { return _IsShowInternalTran; }
            set {
                Set(() => IsShowInternalTran, ref _IsShowInternalTran, value);
                if (value) {
                    //Show
                    TransferResult = TransferResult_org;
                } else {
                    //Hide
                    TransferResult = new ObservableCollection<SetTransferCentreResult>(TransferResult_org.Where(q => q.wIsInternalTran == 'N').ToList());
                }
            }
        }

        private bool _IsShowRemark = true;

        public bool IsShowRemark {
            get { return _IsShowRemark; }
            set {
                Set(() => IsShowRemark, ref _IsShowRemark, value);
                if (value) {
                    //Show
                    HideColumns = "";
                } else {
                    //Hide
                    //HideColumns = "11,12";
                    HideColumns = "9,10";
                }
            }
        }

        private string __HideColumns = "";
        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }


        public System.Windows.Input.ICommand SubmitCommand {
            get {
                return Binding_RelayCommand(CommandLst.SaveCommand);
            }
        }

        protected RelayCommand _CancelCommand;
        public RelayCommand CancelCommand {
            get {
                return _CancelCommand ??
                       (_CancelCommand =
                           new RelayCommand(() => PopupClose(false))
                       );
            }
        }

        private Visibility _VisShowInternalTran = Visibility.Visible;
        public Visibility VisShowInternalTran { get { return _VisShowInternalTran; } set { Set(() => VisShowInternalTran, ref _VisShowInternalTran, value); } }



        public override void Run_SaveCommand() {
            try {
                IsBusy1 = true;

                if (ParamIn.bFunctionCd == "USRCAPITALTRANDTL") {
                    var _rt = ParamIn.bData as SetUsrCapitalRt;
                    _rt.pTryRun = 'N';
                    _rt.pAuthBy = UpdateAuthRid ?? 0;

                    SetUsrCapitalRp _u = __repository.SetUsrCapital(_rt);
                    if (_rt.pIsPrint) {

                        print(_u.wLst.FirstOrDefault().RowID ?? 0, _u.wLst.FirstOrDefault().wTransferType);
                    }
                    if (_u.ErrCode == 0) {
                        Run_CloseCommand(true);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + _u.msg);
                    }
                    //string _wGUID = "";
                    //if (_u.wLst.Count() > 0) {
                    //    _wGUID = _u.wLst.FirstOrDefault().wGuid;
                    //}
                } else if (ParamIn.bFunctionCd == "USRCHIPTRANWITHDRAW") {
                    var _rt = ParamIn.bData as SetUsrChipTranWithdrawRt;
                    _rt.pTryRun = 'N';
                    _rt.pAuthBy = UpdateAuthRid ?? 0;

                    SetUsrChipTranWithdrawRp _u = __repository.SetUsrChipTranWithdraw(_rt);
                    if (_rt.pIsPrint) {

                        print(_u.wLst.FirstOrDefault().RowID ?? 0, _u.wLst.FirstOrDefault().wTransferType);
                    }
                    if (_u.ErrCode == 0) {
                        Run_CloseCommand(true);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + _u.msg);
                    }
                    //string _wGUID = "";
                    //if (_u.wLst.Count() > 0) {
                    //    _wGUID = _u.wLst.FirstOrDefault().wGuid;
                    //}
                } else if (ParamIn.bFunctionCd == "USRCHIPTRANDTL") {
                    var _rt = ParamIn.bData as SetUsrChipTranEditRt;
                    _rt.pTryRun = 'N';
                    _rt.pAuthBy = UpdateAuthRid ?? 0;

                    SetUsrChipTranEditRp _u = __repository.SetUsrChipTranEdit(_rt);

                    if (_u.ErrCode == 0) {
                        Run_CloseCommand(true);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + _u.msg);
                    }
                    //string _wGUID = "";
                    //if (_u.wLst.Count() > 0) {
                    //    _wGUID = _u.wLst.FirstOrDefault().wGuid;
                    //}
                }
                //List<SetTransferCentreSMSModel> _SetTransferCentreSMSModel = _u.wLst.Select(s => s.CastWithPropertyNames<Share.Models.SetTransferCentreSMSModel>()).ToList();
                //if (SysInfo.GetLoginInfoSysParam("IS_USE_SMS_CENTRE", "") == "Y")
                //    SendSMSCentre(_wGUID, _SetTransferCentreSMSModel);

                base.Run_SaveCommand();
            } finally {
                IsBusy1 = false;
            }

        }

        private void print(long pRowId, string pTransferType) {
            BaseSinglePrint(pRowId, pTransferType);
        }



    }

}