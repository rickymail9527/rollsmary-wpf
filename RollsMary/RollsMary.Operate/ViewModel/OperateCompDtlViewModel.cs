using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.Service;
using RollsMary.Operate.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;
using System.Windows.Media;

namespace RollsMary.Operate.ViewModel {
    /// <summary>
    /// 營運公司記錄
    /// </summary>
    public class OperateCompDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<OperateCompDtlViewModel>(TypeKey);
        }

        #region private properties
        private OperateDbRepository __repositoryDb;
        #endregion

        #region Constructor
        public OperateCompDtlViewModel() {
            __repositoryDb = new OperateDbRepository();
        }
        #endregion

        #region override

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.OPERATECOMPDTL;
            ModuleTitle = Lang.ePopupOperateCompDtl;
            SetDtlTitleName(Lang.ePopupOperateCompDtl);
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn.bActionType == ActionType.EDIT) {
                Set_CommandEnable(CommandLst.AddCommand, true);
                VisStatusTerminateDate = Visibility.Visible;

            } else {
                Set_CommandEnable(CommandLst.AddCommand, false);
                VisStatusTerminateDate = Visibility.Collapsed;
            }
            LoadOpComp();
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            //20170307 保證金不用再輸入了
            //if (CompEntry.wCredit <= 0) {
            //    ShowMessage(DialogType.Caution, Lang.global_msgErrOpCompCreditSmallerThanZero);
            //    return false;
            //}

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void Run_AddCommand() {
            base.Run_AddCommand();
            var obj = new GetOperateCompDtlResult() {
                wOperateCompRID = CompEntry.RowID,
                RowID = -1
            };
            ModelBase _param = new ModelBase() { bRowID = -1, bData = obj, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.OPERATECOMPSHAREDTL };
            NavigaPage(_param);
        }


        #endregion

        #region ICommands

        private ICommand _EditGrid;
        public ICommand EditGrid {
            get {
                if (_EditGrid == null) {
                    _EditGrid = new RelayCommand<GetOperateCompDtlResult>(OnEditGrid);
                }
                return _EditGrid;
            }
        }

        #endregion

        #region properties

        private GetOperateCompLstResult _CompEntry;
        public GetOperateCompLstResult CompEntry {
            get { return _CompEntry; }
            set { Set(() => CompEntry, ref _CompEntry, value); }
        }

        private UcListViewModel _UcListVM;
        public UcListViewModel UcListVM {
            get {
                if (_UcListVM == null) {
                    _UcListVM = new UcListViewModel() { ItemList = Share.Global.OptionLst.TableStatusLst.Options, ItemListName = Lang.txtStatus };
                }
                return _UcListVM;
            }
        }

        public UcAmountViewModel _UcCreditVM;
        public UcAmountViewModel UcCreditVM {
            get {
                if (_UcCreditVM == null) {
                    _UcCreditVM = new UcAmountViewModel() {
                        wTxtAmount = Lang.txtOperateCompCredit,
                        wTxtAmountHKD = Lang.txtOperateCompCreditBal,
                        //VisAmountHKD = System.Windows.Visibility.Visible,
                        VisCurrCode = System.Windows.Visibility.Collapsed,
                        //VisFxRate = System.Windows.Visibility.Collapsed,
                        IsReadOnlywAmount = false
                    };
                }
                return _UcCreditVM;
            }
        }

        private Visibility _VisStatusTerminateDate;
        public Visibility VisStatusTerminateDate {
            get { return _VisStatusTerminateDate; }
            set {
                Set(() => VisStatusTerminateDate, ref _VisStatusTerminateDate, value);
            }
        }

        private ObservableCollection<GetOperateCompDtlResult> _OperateCompDtlLst;
        public ObservableCollection<GetOperateCompDtlResult> OperateCompDtlLst {
            get { return _OperateCompDtlLst; }
            set { Set(() => OperateCompDtlLst, ref _OperateCompDtlLst, value); }
        }

        private UcPagerViewModel _UcPagerOperateCompDtlVM;
        public UcPagerViewModel UcPagerOperateCompDtlVM {
            get {
                if (_UcPagerOperateCompDtlVM == null) {
                    _UcPagerOperateCompDtlVM = new UcPagerViewModel();
                    _UcPagerOperateCompDtlVM.PropertyChanged += UcPagerOperateCompDtlVM_PropertyChanged;
                }
                return _UcPagerOperateCompDtlVM;
            }
        }

        private decimal _wCreditBal;
        /// <summary>
        /// 保证金存额
        /// </summary>
        public decimal wCreditBal {
            get { return _wCreditBal; }
            set { Set(() => wCreditBal, ref _wCreditBal, value); }
        }

        private SolidColorBrush _FgCreditBal;
        public SolidColorBrush FgCreditBal {
            get { return _FgCreditBal; }
            set { Set(() => FgCreditBal, ref _FgCreditBal, value); }
        }

        #endregion

        #region functions

        private async void LoadOpCompDtlLst() {
            IsBusy = true;
            try {
                if (ParamIn.bRowID > 0 && ParamIn.bActionType == ActionType.EDIT) {
                    GetOperateCompDtlRt _rt = new GetOperateCompDtlRt() {
                        pCompRID = ParamIn.bRowID,
                        bPageNum = UcPagerOperateCompDtlVM.PageNum,
                        bPageSize = UcPagerOperateCompDtlVM.PageSize
                    };
                    var _rp = await __repositoryDb.GetOperateCompDtl(_rt);
                    if (_rp.msg == "OK") {
                        if (_rp.wRecordCount > 0) {
                            //RollsMary_Operate  Db
                            List<GetOperateCompDtlResult> _compDtlLst = new List<GetOperateCompDtlResult>(_rp.wLst);

                            OperateCompDtlLst = new ObservableCollection<GetOperateCompDtlResult>(_compDtlLst);
                            UcPagerOperateCompDtlVM.RecordCount = _rp.wLst.Select(q => q.wRecordCount).FirstOrDefault() ?? 0;
                        } else {
                            UcPagerOperateCompDtlVM.RecordCount = 0;
                            if (OperateCompDtlLst != null) {
                                OperateCompDtlLst.Clear();
                            }
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                    }
                }
            } finally {
                IsBusy = false;
            }
        }

        private void UcPagerOperateCompDtlVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    LoadOpCompDtlLst();
                    break;
            }
        }

        private async void LoadOpComp() {
            Set_CommandEnable(CommandLst.SaveCommand, false);
            bool isNeedNew = ParamIn.bActionType != ActionType.EDIT;
            if (ParamIn.bActionType == ActionType.EDIT) {
                var _rt = new GetOperateCompLstRt() {
                    pRowID = ParamIn.bRowID
                };
                var _rp = await __repositoryDb.GetOperateCompLst(_rt);
                if (SysInfo.IsOK(_rp.msg)) {
                    if (_rp.wLst.Count() > 0) {
                        CompEntry = _rp.wLst.First();
                        UcListVM.SelectedItem = UcListVM.ItemList.FirstOrDefault(q => q.Key == CompEntry.wStatus.ToString());
                        if (CompEntry.wStatus == 'C') {
                            Set_CommandEnable(CommandLst.AddCommand, false);
                            VisStatusTerminateDate = Visibility.Visible;
                        } else {
                            VisStatusTerminateDate = Visibility.Collapsed;
                            Set_CommandEnable(CommandLst.AddCommand, true);
                        }
                        if (CompEntry.wCreditBalHKD < 0) {
                            FgCreditBal = Brushes.Red;
                        } else {
                            FgCreditBal = Brushes.Black;
                        }
                        LoadOpCompDtlLst();
                    } else {
                        isNeedNew = false;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }

            }
            if (isNeedNew) {
                CompEntry = new GetOperateCompLstResult() {
                    wCompCName = "",
                    wStatus = 'O',
                    wRemark = "",
                    wCreateDateTime = DateTime.UtcNow.AddHours(8),
                    wTerminatedDateTime = null,
                    wAppBidTakeRest = 'Y',
                    wIsOutside = 'N',
                    wIsCheckCredit = 'N',
                    wIsCheckCreditAddCapital = 'N',
                    wCreditHoldMultiple = 1,
                    wMain = false,
                    wUpdBy = 0,
                    wUpdDt = DateTime.UtcNow.AddHours(8),
                    wCredit = 0,
                    wCompGroup = "",
                    wIsMainComp = 'N',
                    wIsOperateComp = 'Y',
                    wCreditBalHKD = 0,
                };

                UcListVM.SelectedItem = UcListVM.ItemList.FirstOrDefault(q => q.Key == "O");
            }
            Set_CommandEnable(CommandLst.SaveCommand, true);
        }

        private async void SaveData() {
            if (ParamIn.bActionType == ActionType.INSERT) {

                CompEntry.wIsSystem = 'N';
            } else if (ParamIn.bActionType == ActionType.EDIT) {
                CompEntry.wStatus = char.Parse(UcListVM.Key);
                CompEntry.wIsSystem = 'N';
                if (CompEntry.wStatus == 'C') {
                    CompEntry.wTerminatedDateTime = DateTime.UtcNow.AddHours(8);
                } else if (CompEntry.wStatus == 'O') {
                    CompEntry.wTerminatedDateTime = null;
                }

            }
            CompEntry.wUpdBy = base.UpdateUserRid ?? 0;
            CompEntry.wUpdDt = DateTime.UtcNow.AddHours(8);
            List<GetOperateCompLstResult> lst = new List<GetOperateCompLstResult>();
            lst.Add(CompEntry);

            var _rt = new SetOperateCompRt() {
                pCompLst = lst.ToArray(),
                pActionType = ParamIn.bActionType == ActionType.EDIT ? 'U' : 'I',
                pMainCompNo = LoginInfo.wCompMainNo,
                pNonceToken = null
            };
            var _rp = await __repositoryDb.SetOperateComp(_rt);
            if (SysInfo.IsOK(_rp.msg)) {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }
        }

        private void NavigaPage(ModelBase pParam) {
            CreatePopup(typeof(OperateCompShareDtlView).Module.Name, typeof(OperateCompShareDtlView).FullName, "", pParam, true, pParam.bActionType, false);
            LoadOpCompDtlLst();
        }

        private void OnEditGrid(GetOperateCompDtlResult item) {
            ModelBase _param = new ModelBase() { bRowID = -1, bData = item, bActionType = ActionType.EDIT, bFunctionCd = ViewModelCode.OPERATECOMPSHAREDTL };
            NavigaPage(_param);
        }
        #endregion
    }
}
