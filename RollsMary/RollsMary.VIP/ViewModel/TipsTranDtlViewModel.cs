using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.VIP.Service;
using RollsMary.VIP.VIPService;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;


namespace RollsMary.VIP.ViewModel {
    public class TipsTranDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TipsTranDtlViewModel>(TypeKey);
            //  GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
        }

        public TipsTranDtlViewModel(IVIPRepository pRepository) {
            __repository = pRepository;
        }

        public override bool Before_SaveCommand() {
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            Save_Data();
            base.Run_SaveCommand();
        }

        public override void Run_DelCommand() {
            Del_Data();
            base.Run_DelCommand();
        }

        #region "private properties"
        private IVIPRepository __repository;

        #endregion "private properties"

        private GetTipsTranFilterResult _DataSet_TipsTran_Original;
        public GetTipsTranFilterResult DataSet_TipsTran_Original {
            get {
                if (_DataSet_TipsTran_Original == null) _DataSet_TipsTran_Original = new GetTipsTranFilterResult();
                return _DataSet_TipsTran_Original;
            }
            set {
                if (_DataSet_TipsTran_Original == null) _DataSet_TipsTran_Original = new GetTipsTranFilterResult();
                Set(() => DataSet_TipsTran_Original, ref _DataSet_TipsTran_Original, value);
            }
        }

        private GetTipsTranFilterResult _DataSet_TipsTran;
        public GetTipsTranFilterResult DataSet_TipsTran {
            get {
                if (_DataSet_TipsTran == null) _DataSet_TipsTran = new GetTipsTranFilterResult();
                return _DataSet_TipsTran;
            }
            set {
                if (_DataSet_TipsTran == null) _DataSet_TipsTran = new GetTipsTranFilterResult();
                Set(() => DataSet_TipsTran, ref _DataSet_TipsTran, value);
                RaisePropertyChanged("DataSet_TipsTran");
            }
        }

        private ObservableCollection<GetAgentByAgentCode_UserControlResult> _DataSet_TipsTranAgentLst;
        public ObservableCollection<GetAgentByAgentCode_UserControlResult> DataSet_TipsTranAgentLst {
            get {
                if (_DataSet_TipsTranAgentLst == null) _DataSet_TipsTranAgentLst = new ObservableCollection<GetAgentByAgentCode_UserControlResult>();
                return _DataSet_TipsTranAgentLst;
            }
            set {
                if (_DataSet_TipsTranAgentLst == null) _DataSet_TipsTranAgentLst = new ObservableCollection<GetAgentByAgentCode_UserControlResult>();
                Set(() => DataSet_TipsTranAgentLst, ref _DataSet_TipsTranAgentLst, value);
                RaisePropertyChanged("DataSet_TipsTranAgentLst");
            }
        }

        private ObservableCollection<GetUsrResult> _DataSet_TipsTranUserLst;
        public ObservableCollection<GetUsrResult> DataSet_TipsTranUserLst {
            get {
                if (_DataSet_TipsTranUserLst == null) _DataSet_TipsTranUserLst = new ObservableCollection<GetUsrResult>();
                return _DataSet_TipsTranUserLst;
            }
            set {
                if (_DataSet_TipsTranUserLst == null) _DataSet_TipsTranUserLst = new ObservableCollection<GetUsrResult>();
                Set(() => DataSet_TipsTranUserLst, ref _DataSet_TipsTranUserLst, value);
                RaisePropertyChanged("DataSet_TipsTranUserLst");
            }
        }

        private bool _EditMode = false;
        public bool EditMode {
            get { return _EditMode; }
            set {
                Set(() => EditMode, ref _EditMode, value);
                RaisePropertyChanged("EditMode");

            }
        }



        private UcAgentViewModel _UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                //Load when using control
                if (_UcAgentVM == null) {
                    _UcAgentVM = new UcAgentViewModel(this.FunctionCd);
                    _UcAgentVM.isVisRating = System.Windows.Visibility.Collapsed;
                    //_UcAgentCodeVM.PropertyChanged += _UcAgentCodeVM_PropertyChanged;
                }
                return _UcAgentVM;
            }
        }

        private UcUserViewModel _UcStaffVM;
        public UcUserViewModel UcStaffVM {
            get {
                if (_UcStaffVM == null) {
                    _UcStaffVM = new UcUserViewModel();
                    _UcStaffVM.wDeptFilter = "HOUSEKEEPER";
                }
                return _UcStaffVM;
            }
            set {
                Set(() => UcStaffVM, ref _UcStaffVM, value);
            }
        }

        private UcUserViewModel _UcStaffVMDepositor;
        public UcUserViewModel UcStaffVMDepositor {
            get {
                if (_UcStaffVMDepositor == null) {
                    _UcStaffVMDepositor = new UcUserViewModel();
                    _UcStaffVMDepositor.wDeptFilter = "HOUSEKEEPER";
                }
                return _UcStaffVMDepositor;
            }
            set {
                Set(() => UcStaffVMDepositor, ref _UcStaffVMDepositor, value);
            }
        }

        private UcUserViewModel _UcStaffVMManager;
        public UcUserViewModel UcStaffVMManager {
            get {
                if (_UcStaffVMManager == null) {
                    _UcStaffVMManager = new UcUserViewModel();
                    _UcStaffVMManager.wDeptFilter = "HOUSEKEEPER";
                }
                return _UcStaffVMManager;
            }
            set {
                Set(() => UcStaffVMManager, ref _UcStaffVMManager, value);
            }
        }

        private List<Option> _TeamFollowStaff = new List<Option>();
        public List<Option> TeamFollowStaff {
            get {
                return _TeamFollowStaff;
            }
            set { Set(() => TeamFollowStaff, ref _TeamFollowStaff, value); }
        }

        private UcDepartmentViewModel _UcTeamMemberVM;
        public UcDepartmentViewModel UcTeamMemberVM {
            get {
                //Load when using control
                if (_UcTeamMemberVM == null) {
                    _UcTeamMemberVM = new UcDepartmentViewModel();

                }
                return _UcTeamMemberVM;
            }
        }



        private ICommand __AddTipsTranUsrCommand;
        public ICommand AddTipsTranUsrCommand {
            get {
                if (__AddTipsTranUsrCommand == null) {
                    __AddTipsTranUsrCommand = new RelayCommand<object>((param) => AddTipsTranUsrCommandAction());
                }
                return __AddTipsTranUsrCommand;
            }
        }

        private ICommand __AddTipsTranAgentCommand;
        public ICommand AddTipsTranAgentCommand {
            get {
                if (__AddTipsTranAgentCommand == null) {
                    __AddTipsTranAgentCommand = new RelayCommand<object>((param) => AddTipsTranAgentCommandAction());
                }
                return __AddTipsTranAgentCommand;
            }
        }

        private ICommand _RemoveUserCommand;
        public ICommand RemoveUserCommand {
            get {
                if (_RemoveUserCommand == null) {
                    _RemoveUserCommand = new RelayCommand<GetUsrResult>((param) => RemoveUserCommandAction(param));
                }
                return _RemoveUserCommand;
            }
        }

        private ICommand _RemoveAgentCommand;
        public ICommand RemoveAgentCommand {
            get {
                if (_RemoveAgentCommand == null) {
                    _RemoveAgentCommand = new RelayCommand<GetAgentByAgentCode_UserControlResult>((param) => RemoveAgentCommandAction(param));
                }
                return _RemoveAgentCommand;
            }
        }

        private ICommand __CancelCommand;
        public ICommand CancelCommand {
            get {
                if (__CancelCommand == null) {
                    __CancelCommand = new RelayCommand<object>((param) => OnCancel());
                }
                return __CancelCommand;
            }
        }

        private ICommand __ConfirmCommand;
        public ICommand ConfirmCommand {
            get {
                if (__ConfirmCommand == null) {
                    __ConfirmCommand = new RelayCommand<object>((param) => OnConfirm());
                }
                return __ConfirmCommand;
            }
        }



        #region "public function"
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.TIPSTRANDTL;
            ModuleTitle = Lang.txtCreateTipsTranRecord;
            TitleName = Lang.txtCreateTipsTranRecord;

            base.Set_ViewModel();
        }

        public override void Preload() {
            // Run_Base_Command(CommandLst.SearchCommand);

            InitControl();

            if (ParamIn.bActionType == ActionType.INSERT) {
                DataSet_TipsTran = new GetTipsTranFilterResult() {
                    wCurDateTime = DateTime.Now,
                    wUpdDt = DateTime.Now
                };
                EditMode = false;
                DataSet_TipsTran.wStatus = 'O';
            } else if (ParamIn.bActionType == ActionType.UPDATE) {
                if (ParamIn.bData is GetTipsTranFilterResult) {
                    DataSet_TipsTran = ParamIn.bData as GetTipsTranFilterResult;
                    DataSet_TipsTran_Original = ParamIn.bData as GetTipsTranFilterResult;

                    if (DataSet_TipsTran.wAgentLstData != null)
                        foreach (GetTipsTranFilterAgentLst data in DataSet_TipsTran.wAgentLstData) {
                            GetAgentByAgentCode_UserControlResult converted = new GetAgentByAgentCode_UserControlResult() {
                                wAgentCodeIn = data.wAgentCodeIn,
                                wAgentCode = data.wAgentCode,
                                wCName = data.wCName
                            };
                            DataSet_TipsTranAgentLst.Add(converted);
                        }

                    if (DataSet_TipsTran.wUsrLstData != null)
                        foreach (GetTipsTranFilterUsrLst data in DataSet_TipsTran.wUsrLstData) {
                            GetUsrResult converted = new GetUsrResult() {
                                RowID = data.wRowID,
                                wCName = data.wCName,
                                wName = data.wName,
                                wTitle = data.wTitle,
                                wUsrId = data.wUsrId

                            };
                            DataSet_TipsTranUserLst.Add(converted);
                        }

                    UcStaffVMManager.wIsEnabled = false;
                }
                EditMode = true;

                //UcStaffVMDepositor.wDepositor = DataSet_TipsTran.wTranByCName;
                // UcStaffVMDepositor.wUsrRid = DataSet_TipsTran.wTranByUsrID;

                UcStaffVMDepositor.SetUsrData(DataSet_TipsTran.wTranByRowID.GetValueOrDefault());

                //UcStaffVMManager.wDepositor = DataSet_TipsTran.wCrtByCName;
                //UcStaffVMManager.wUsrRid = DataSet_TipsTran.wCrtByUsrID;

                UcStaffVMManager.SetUsrData(DataSet_TipsTran.wCrtByRowID.GetValueOrDefault());

                // RaisePropertyChanged("UcStaffVMDepositor");
            }

            // LoadData();
            base.Preload();
        }

        public override void Run_SearchCommand() {
            //  LoadData(true);
            base.Run_SearchCommand();
        }
        #endregion

        #region "private function"
        private void InitControl() {
            TeamFollowStaff.Add(new Option {
                KeyID = 0,
                Title = Lang.txtAll
            });

            foreach (var item in UcTeamMemberVM.AllTeamMemberResult.Where(x => x.wDept == "HOUSEKEEPER").Select(i => new { i.wUsrRID, i.wCName }).Distinct()) {
                TeamFollowStaff.Add(new Option {
                    KeyID = item.wUsrRID ?? 0,
                    Title = item.wCName
                });
            }
        }

        private void Save_Data(bool deleteMode = false) {
            try {
                bool depositMode = false;
                IsBusy = true;
                SetTipsTranRp _rp = null;
                SetTipsTranRt _rt = null;

                //   if (ParamIn.bActionType == ActionType.INSERT) 
                DataSet_TipsTran.wCrtBy = UpdateUserRid ?? 0;
                //  else if (ParamIn.bActionType == ActionType.UPDATE) 
                DataSet_TipsTran.wUpdBy = UpdateUserRid ?? 0;

                List<AgentLstDataModel> AgentLst = new List<AgentLstDataModel>();
                List<StaffLstDataModel> StaffLst = new List<StaffLstDataModel>();

                if (DataSet_TipsTranAgentLst != null)
                    foreach (GetAgentByAgentCode_UserControlResult agent in DataSet_TipsTranAgentLst) {
                        AgentLstDataModel AgentLstData = new AgentLstDataModel() {
                            wAgentCodeIn = Convert.ToInt64(agent.wAgentCodeIn)
                        };
                        AgentLst.Add(AgentLstData);
                    }

                if (DataSet_TipsTranUserLst != null)
                    foreach (GetUsrResult staff in DataSet_TipsTranUserLst) {
                        StaffLstDataModel StaffLstData = new StaffLstDataModel() {
                            wUsrID = staff.RowID
                        };
                        StaffLst.Add(StaffLstData);
                    }


                _rt = new SetTipsTranRt() {
                    // pAgentCodeIn = DataSet_TipsTran.agent
                    pRowID = LongToNull(DataSet_TipsTran.RowID),
                    pLocation = DataSet_TipsTran.wRegion,
                    pAgentList = AgentLst.ToArray(),
                    pStaffList = StaffLst.ToArray(),
                    pCurrencyCode = DataSet_TipsTran.wCurrCode_Org,
                    pAmount = DataSet_TipsTran.wAmount_Org,
                    pPaymentMethod = DataSet_TipsTran.wPaymentMethod,
                    pManagerRemark = string.IsNullOrEmpty(DataSet_TipsTran.wRemark_Org) ? "" : DataSet_TipsTran.wRemark_Org,
                    pManagerUsrId = UcStaffVMManager.UsrData.RowID,
                    pUpdUsrId = DataSet_TipsTran.wUpdBy,
                    pStatus = 'O'
                };


             //   if (EditMode) {
                    if ((DataSet_TipsTran.wStatus == 'C') && !deleteMode) {
                        _rt.pRefAmount = DataSet_TipsTran.wAmount;
                        _rt.pRefInvoiceNo = DataSet_TipsTran.wRefNo;
                        _rt.pRefCurrencyCode = DataSet_TipsTran.wCurrCode;
                        _rt.pDepositorRemark = string.IsNullOrEmpty(DataSet_TipsTran.wRemark) ? "" : DataSet_TipsTran.wRemark;
                        _rt.pDepositorUsrId = UcStaffVMDepositor.UsrData.RowID;
                        depositMode = true;
                    }

            //    }

                _rt.pStatus = deleteMode ? 'D' : DataSet_TipsTran.wStatus;
                _rp = __repository.SetTipsTran(_rt, depositMode);

                if (_rp.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    base.Run_CloseCommand(PopupResultType.Success);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }


        private bool ValidationChecking() {
            //validation
            if (DataSet_TipsTranAgentLst.Count == 0) {
                ShowMessage(DialogType.Error, Lang.txtInTouchInputErr_Agent);
                return false;
            }

            if (DataSet_TipsTranUserLst.Count == 0) {
                ShowMessage(DialogType.Error, Lang.txtInputErr_staff);
                return false;
            }

            if (DataSet_TipsTran.wAmount_Org == 0) {
                ShowMessage(DialogType.Error, Lang.txtInputErr_Amount);
                return false;
            }

            if (UcStaffVMManager.UsrData == null) {
                ShowMessage(DialogType.Error, Lang.txtInputErr_Manager);
                return false;
            }


        //    if (EditMode) {
                //validaton
                if (DataSet_TipsTran.wStatus == 'C') {
                    if (DataSet_TipsTran.wAmount == 0) {
                        ShowMessage(DialogType.Error, Lang.txtInputErr_DepositAmount);
                        return false;
                    }

                    if (string.IsNullOrEmpty(DataSet_TipsTran.wRefNo)) {
                        ShowMessage(DialogType.Error, Lang.txtInputErr_DepositRefNo);
                        return false;
                    }

                    if (string.IsNullOrEmpty(DataSet_TipsTran.wCurrCode)) {
                        ShowMessage(DialogType.Error, Lang.txtInputErr_CurCode);
                        return false;
                    }

                    if (UcStaffVMDepositor.UsrData == null) {
                        ShowMessage(DialogType.Error, Lang.txtInputErr_Depositor);
                        return false;
                    }
                }
            //}
            return true;
        }

        private void Del_Data() {
            Save_Data(true);
        }

        private long? LongToNull(long val) {
            if (val == 0)
                return null;
            else
                return val;
        }

        private void AddTipsTranUsrCommandAction() {

            if (UcStaffVM.UsrData != null) {
                GetUsrResult selectedUsrRowID = new GetUsrResult {
                    RowID = UcStaffVM.UsrData.RowID,
                    wUsrId = UcStaffVM.UsrData.wUsrId,
                    wCName = UcStaffVM.UsrData.wUsrCName
                };

                if (selectedUsrRowID != null) {
                    if (DataSet_TipsTranUserLst.Where(a => a.RowID == selectedUsrRowID.RowID).Count() == 0)
                        DataSet_TipsTranUserLst.Add(selectedUsrRowID);
                }
            }
        }

        private void AddTipsTranAgentCommandAction() {
            GetAgentByAgentCode_UserControlResult data = UcAgentVM.AgentData;
            if (data != null) {
                if (DataSet_TipsTranAgentLst.Where(a => a.wAgentCodeIn == data.wAgentCodeIn).Count() == 0)
                    DataSet_TipsTranAgentLst.Add(data);
            }
        }

        private void RemoveUserCommandAction(GetUsrResult pRecord) {
            try {
                DataSet_TipsTranUserLst.Remove(pRecord);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        private void RemoveAgentCommandAction(GetAgentByAgentCode_UserControlResult pRecord) {
            try {
                DataSet_TipsTranAgentLst.Remove(pRecord);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        private void OnCancel() {
            PopupClose(false);
        }

        private void OnConfirm() {
            if (ValidationChecking()) {
                if (EditMode) {
                    Check_ActionCodeProcess("UPDATE", new ModelBase() {
                        bActionType = ActionType.UPDATE
                    }, ViewModelCode.TIPSTRANDTL);
                } else {
                    Check_ActionCodeProcess("INSERT", new ModelBase() {
                        bActionType = ActionType.INSERT
                    }, ViewModelCode.TIPSTRANDTL);
                }
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            Save_Data();
        }





        #endregion
    }
}
