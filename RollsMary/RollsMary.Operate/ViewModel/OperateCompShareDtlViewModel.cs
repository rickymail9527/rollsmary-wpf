using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Linq;
using System.Windows;

namespace RollsMary.Operate.ViewModel {
    /// <summary>
    /// 營運公司股東記錄
    /// </summary>
    public class OperateCompShareDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<OperateCompShareDtlViewModel>(TypeKey);
        }

        #region private properties
        private OperateDbRepository __repositoryDb;
        #endregion

        #region Constructor
        public OperateCompShareDtlViewModel() {
            __repositoryDb = new OperateDbRepository();
        }
        #endregion

        #region override

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.OPERATECOMPSHAREDTL;
            ModuleTitle = Lang.ePopupOperateCompShareDtl;
            SetDtlTitleName(Lang.ePopupOperateCompShareDtl);
            base.Set_ViewModel();
        }

        public override void Preload() {
            OpCompDtlEntry = ParamIn.bData as GetOperateCompDtlResult;

            if (ParamIn.bActionType == ActionType.INSERT) {
                UcAgentVM.wAgentCodeIn = null;
                UcListVM.SelectedItem = UcListVM.ItemList.Where(q => q.Key == "A").FirstOrDefault();
            } else {
                //加上以下幾行，避免Load Data時一閃的問題（因為LoadOpCompDtlByAgent時需要時間）
                if (OpCompDtlEntry != null) {
                    IsManagement = OpCompDtlEntry.wIsManagement == 'Y';
                    VisSpStatusTerminateDate = OpCompDtlEntry.wStatus == 'T' ? Visibility.Visible : Visibility.Collapsed;
                }

            }
            LoadOpCompDtlByAgent();
            base.Preload();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }
        #endregion

        #region properties

        private GetOperateCompDtlResult _OpCompDtlEntry;
        public GetOperateCompDtlResult OpCompDtlEntry {
            get {
                return _OpCompDtlEntry;
            }
            set {
                Set(() => OpCompDtlEntry, ref _OpCompDtlEntry, value);
            }
        }

        private UcAgentViewModel _UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (_UcAgentVM == null) {
                    _UcAgentVM = new UcAgentViewModel(this.FunctionCd);
                    _UcAgentVM.wAgentCodeText = Lang.mAgent;
                    _UcAgentVM.PropertyChanged += _UcAgentVM_PropertyChanged;
                }
                return _UcAgentVM;
            }
        }

        private UcListViewModel _UcListVM;
        public UcListViewModel UcListVM {
            get {
                if (_UcListVM == null) {
                    _UcListVM = new UcListViewModel() { ItemList = Share.Global.OptionLst.ActiveStatusLst.Options, ItemListName = Lang.txtStatus };
                }
                return _UcListVM;
            }
        }

        private List<GetOperateCompDtlResult> _AllShare;
        /// <summary>
        /// 所有股东
        /// </summary>
        public List<GetOperateCompDtlResult> AllShare {
            get {
                if (_AllShare == null) _AllShare = new List<GetOperateCompDtlResult>();
                return _AllShare;
            }
        }

        private Visibility _VisSpStatusTerminateDate;
        public Visibility VisSpStatusTerminateDate {
            get { return _VisSpStatusTerminateDate; }
            set { Set(() => VisSpStatusTerminateDate, ref _VisSpStatusTerminateDate, value); }
        }

        private bool? _IsDpCreateDateEnable;
        public bool? IsDpCreateDateEnable {
            get {
                if (_IsDpCreateDateEnable == null) {
                    _IsDpCreateDateEnable = true;
                }
                return _IsDpCreateDateEnable.Value;
            }
            set {
                Set(() => IsDpCreateDateEnable, ref _IsDpCreateDateEnable, value);
            }
        }

        private Visibility _VisUcAgentView;
        public Visibility VisUcAgentView {
            get { return _VisUcAgentView; }
            set { Set(() => VisUcAgentView, ref _VisUcAgentView, value); }
        }

        private string _AppsNewPassword;
        public string AppsNewPassword {
            get { return _AppsNewPassword; }
            set { Set(() => AppsNewPassword, ref _AppsNewPassword, value); }
        }

        private string _AppsConfirmNewPassword;
        public string AppsConfirmNewPassword {
            get { return _AppsConfirmNewPassword; }
            set { Set(() => AppsConfirmNewPassword, ref _AppsConfirmNewPassword, value); }
        }

        private string _AppsNewBidPassword;
        public string AppsNewBidPassword {
            get { return _AppsNewBidPassword; }
            set { Set(() => AppsNewBidPassword, ref _AppsNewBidPassword, value); }
        }

        private string _AppsConfirmNewBidPassword;
        public string AppsConfirmNewBidPassword {
            get { return _AppsConfirmNewBidPassword; }
            set { Set(() => AppsConfirmNewBidPassword, ref _AppsConfirmNewBidPassword, value); }
        }

        private bool _IsManagement;
        public bool IsManagement {
            get { return _IsManagement; }
            set {
                Set(() => IsManagement, ref _IsManagement, value);
                OnIsManagement(value);
            }
        }
        #endregion

        #region functions

        private async void LoadOpCompDtlByAgent() {
            if (OpCompDtlEntry == null) {
                return;
            }
            var _rt = new GetOperateCompDtlRt() {
                pCompRID = OpCompDtlEntry.wOperateCompRID,
                pRowID = OpCompDtlEntry.RowID,
                pAgentCodeIn = UcAgentVM.wAgentCodeIn
            };
            var _rp = await __repositoryDb.GetOperateCompDtlByAgentCodeIn(_rt);
            if (SysInfo.IsOK(_rp.msg)) {
                LoadAllShareByCompRID();// 加载所有股东
                if (PageActionType == ActionType.INSERT) {
                    UcListVM.SelectedValue = "A";

                    VisSpStatusTerminateDate = Visibility.Collapsed;
                    OpCompDtlEntry.wCreateDateTime = DateTime.UtcNow.AddHours(8);
                    OpCompDtlEntry.wCurDateTime = DateTime.UtcNow.AddHours(8);
                    OpCompDtlEntry.wAgentCodeIn = "";
                    OpCompDtlEntry.wCName = "";
                    OpCompDtlEntry.wTelSMS = "";
                    OpCompDtlEntry.wRemark = "";
                    OpCompDtlEntry.wShare = 0;
                    OpCompDtlEntry.wStatus = 'A';
                    OpCompDtlEntry.wUpdBy = 0;
                    OpCompDtlEntry.wUpdDt = DateTime.UtcNow.AddHours(8);
                } else if (PageActionType == ActionType.EDIT) {
                    OpCompDtlEntry = _rp.wLst.FirstOrDefault();
                    IsManagement = OpCompDtlEntry.wIsManagement == 'Y';
                    UcListVM.SelectedValue = OpCompDtlEntry.wStatus.ToString();
                    VisSpStatusTerminateDate = OpCompDtlEntry.wStatus == 'T' ? Visibility.Visible : Visibility.Collapsed;
                    UcAgentVM.wAgentCodeIn = OpCompDtlEntry.wAgentCodeIn;
                    UcAgentVM.wIsEnabled = false;
                    IsDpCreateDateEnable = false;
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
        }

        private async void LoadAllShareByCompRID() {
            var _rt = new GetOperateCompDtlRt() {
                pCompRID = OpCompDtlEntry.wOperateCompRID
            };
            var _rp = await __repositoryDb.GetOperateCompDtl(_rt);
            if (SysInfo.IsOK(_rp.msg)) {
                if (_rp.wLst != null) {
                    AllShare.AddRange(_rp.wLst);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
        }

        private void _UcAgentVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    if (PageActionType == ActionType.INSERT) {
                        if (AllShare.Any(q => q.wAgentCodeIn == UcAgentVM.wAgentCodeIn)) {
                            OpCompDtlEntry.wCName = string.Empty;
                            OpCompDtlEntry.wTelSMS = string.Empty;
                            OpCompDtlEntry.wShare = null;
                            OpCompDtlEntry.wRemark = string.Empty;
                            ShowMessage(DialogType.Caution, Lang.msgInfoOperateCompAgentAdded);
                        } else {
                            OpCompDtlEntry.wCName = UcAgentVM.AgentData.wCName;
                            OpCompDtlEntry.wTelSMS = UcAgentVM.AgentData.wTelSMS;
                            OpCompDtlEntry.wRemark = UcAgentVM.AgentData.wRemark;
                            UcListVM.SelectedValue = UcAgentVM.AgentData.wStatus.ToString();
                            OpCompDtlEntry.wShare = null;
                            OpCompDtlEntry.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                            VisSpStatusTerminateDate = UcAgentVM.AgentData.wStatus == 'T' ? Visibility.Visible : Visibility.Collapsed;
                        }
                    }
                    break;
            }
        }

        private async void SaveData() {

            if (AppsNewPassword != AppsConfirmNewPassword || AppsNewBidPassword != AppsConfirmNewBidPassword) {
                ShowMessage(DialogType.Error, Lang.msgErrPwdNotMatch);
                return;
            }
            if (string.IsNullOrWhiteSpace(OpCompDtlEntry.wCName)) {
                ShowMessage(DialogType.Information, Lang.global_msgInfoInputMissing);
                return;
            }
            if (!string.IsNullOrWhiteSpace(AppsConfirmNewPassword)) {
                var _rt = new SetChangeAppsPasswordRt() {
                    pAgentCodeIn = UcAgentVM.wAgentCodeIn,
                    pNewPassword = AppsNewPassword,
                    pbigNewPassword = AppsNewBidPassword
                };
                var _rp = await __repositoryDb.OP_SetChangeAppsPassword(_rt);
                if (SysInfo.IsOK(_rp.msg)) {
                    UpdateVwOperateCompDtl();
                } else {
                    Run_CloseCommand();
                }
            } else {
                UpdateVwOperateCompDtl();
            }
        }

        private async void UpdateVwOperateCompDtl() {
            OpCompDtlEntry.wIsSMSShowAgent = 'N';
            OpCompDtlEntry.wIsSMSShowAllRatio = 'N';
            if (IsManagement) {
                OpCompDtlEntry.wIsSMSShowAgent = 'Y';
                OpCompDtlEntry.wIsSMSShowAllRatio = 'Y';
                OpCompDtlEntry.wIsManagement = 'Y';
            } else {
                OpCompDtlEntry.wIsSMSShowAgent = 'N';
                OpCompDtlEntry.wIsSMSShowAllRatio = 'N';
                OpCompDtlEntry.wIsManagement = 'N';
            }
            if (PageActionType == ActionType.INSERT || PageActionType == ActionType.EDIT) {
                OpCompDtlEntry.wStatus = (UcListVM.Key ?? "").FirstOrDefault();
                OpCompDtlEntry.wUpdDt = DateTime.UtcNow.AddHours(8);
                OpCompDtlEntry.wSendSMS = OpCompDtlEntry.wSendSMS != 'Y' ? 'N' : 'Y';
                OpCompDtlEntry.wUseAppNotify = OpCompDtlEntry.wUseAppNotify != 'Y' ? 'N' : 'Y';
                OpCompDtlEntry.wUpdBy = UpdateUserRid ?? 0;
                if (OpCompDtlEntry.wStatus == 'T') {
                    OpCompDtlEntry.wTerminatedDateTime = DateTime.UtcNow.AddHours(8);
                } else {
                    OpCompDtlEntry.wTerminatedDateTime = null;
                }
                var _rt = new SetOperateCompDtlRt() {
                    pActionType = PageActionType == ActionType.INSERT ? 'I' : 'U',
                    pCompDtl = new GetOperateCompDtlResult[] { OpCompDtlEntry },
                    pMainCompNo = LoginInfo.wCompMainNo,
                    pNonceToken = ""
                };
                var _rp = await __repositoryDb.SetOperateCompDtl(_rt);
                if (SysInfo.IsOK(_rp.msg)) {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    Run_CloseCommand();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            }
        }

        private void OnIsManagement(bool pIsManage) {
            if (pIsManage) {
                VisUcAgentView = Visibility.Collapsed;
            } else {
                VisUcAgentView = Visibility.Visible;
            }
            OpCompDtlEntry.wIsManagement = pIsManage ? 'Y' : 'N';
        }

        #endregion
    }
}
