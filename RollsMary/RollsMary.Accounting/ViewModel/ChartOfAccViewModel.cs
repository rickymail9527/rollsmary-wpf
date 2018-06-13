using GalaSoft.MvvmLight.Command;
using RollsMary.Accounting.AccountingService;
using RollsMary.Accounting.Model;
using RollsMary.Accounting.Service;
using RollsMary.Accounting.View;
using RollsMary.Accounting.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Accounting.ViewModel {
    public class ChartOfAccViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            if (_UcChartOfAccVM != null) {
                _UcChartOfAccVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ChartOfAccViewModel>(TypeKey);
        }

        #region properties
        private IAccountingRepository __repository;
        #endregion

        #region Constructor
        public ChartOfAccViewModel(IAccountingRepository repository) {
            __repository = repository;
        }
        #endregion

        #region Getter and Setter
        private ObservableCollection<GetGlCoaLstResult> _GlCoaLstResult;
        public ObservableCollection<GetGlCoaLstResult> GlCoaLstResult {
            get { return _GlCoaLstResult; }
            set { Set(() => GlCoaLstResult, ref _GlCoaLstResult, value); }
        }

        private List<LevelZero> _Lv0Lst;
        public List<LevelZero> Lv0Lst {
            get { return _Lv0Lst; }
            set { Set(() => Lv0Lst, ref _Lv0Lst, value); }
        }

        private bool _ShowExpiredIsChecked;
        public bool ShowExpiredIsChecked {
            get { return _ShowExpiredIsChecked; }
            set {
                Set(() => ShowExpiredIsChecked, ref _ShowExpiredIsChecked, value);
                LoadData();
            }
        }

        private LevelModel _NewSelectedLevel;
        public LevelModel NewSelectedLevel {
            get { return _NewSelectedLevel; }
            set {
                Set(() => NewSelectedLevel, ref _NewSelectedLevel, value);
            }
        }

        private long _OldSelectedLevelRowID;
        public long OldSelectedLevelRowID {
            get { return _OldSelectedLevelRowID; }
            set {
                Set(() => OldSelectedLevelRowID, ref _OldSelectedLevelRowID, value);
            }
        }

        private GetGlCoaLstResult _SelectedGlCoaResult;
        public GetGlCoaLstResult SelectedGlCoaResult {
            get { return _SelectedGlCoaResult; }
            set {
                Set(() => SelectedGlCoaResult, ref _SelectedGlCoaResult, value);
            }
        }

        private bool _FixedAssetsIsChecked;
        public bool FixedAssetsIsChecked {
            get { return _FixedAssetsIsChecked; }
            set {
                Set(() => FixedAssetsIsChecked, ref _FixedAssetsIsChecked, value);
            }
        }

        private bool _CurrentAssetsIsChecked;
        public bool CurrentAssetsIsChecked {
            get { return _CurrentAssetsIsChecked; }
            set {
                Set(() => CurrentAssetsIsChecked, ref _CurrentAssetsIsChecked, value);
            }
        }

        private bool _CurrentLibIsChecked;
        public bool CurrentLibIsChecked {
            get { return _CurrentLibIsChecked; }
            set {
                Set(() => CurrentLibIsChecked, ref _CurrentLibIsChecked, value);
            }
        }

        private bool _CapitalIsChecked;
        public bool CapitalIsChecked {
            get { return _CapitalIsChecked; }
            set {
                Set(() => CapitalIsChecked, ref _CapitalIsChecked, value);
            }
        }

        private bool _ManufacturingAccIsChecked;
        public bool ManufacturingAccIsChecked {
            get { return _ManufacturingAccIsChecked; }
            set {
                Set(() => ManufacturingAccIsChecked, ref _ManufacturingAccIsChecked, value);
            }
        }

        private bool _TradingAccountIsChecked;
        public bool TradingAccountIsChecked {
            get { return _TradingAccountIsChecked; }
            set {
                Set(() => TradingAccountIsChecked, ref _TradingAccountIsChecked, value);
            }
        }

        private bool _GeneralExpenseIsChecked;
        public bool GeneralExpenseIsChecked {
            get { return _GeneralExpenseIsChecked; }
            set {
                Set(() => GeneralExpenseIsChecked, ref _GeneralExpenseIsChecked, value);
            }
        }

        private bool _ProvisionForTaxationIsChecked;
        public bool ProvisionForTaxationIsChecked {
            get { return _ProvisionForTaxationIsChecked; }
            set {
                Set(() => ProvisionForTaxationIsChecked, ref _ProvisionForTaxationIsChecked, value);
            }
        }

        private bool _CreditIsChecked;
        public bool CreditIsChecked {
            get { return _CreditIsChecked; }
            set {
                Set(() => CreditIsChecked, ref _CreditIsChecked, value);
            }
        }

        private bool _DebitIsChecked;
        public bool DebitIsChecked {
            get { return _DebitIsChecked; }
            set {
                Set(() => DebitIsChecked, ref _DebitIsChecked, value);
            }
        }

        private UcChartOfAccViewModel _UcChartOfAccVM;
        public UcChartOfAccViewModel UcChartOfAccVM {
            get {
                if (_UcChartOfAccVM == null) {
                    _UcChartOfAccVM = new UcChartOfAccViewModel();
                }
                return _UcChartOfAccVM;
            }
            set {
                Set(() => UcChartOfAccVM, ref _UcChartOfAccVM, value);
            }
        }

        #endregion

        #region Command
        private ICommand _selectedItemChangedCommand;
        public ICommand SelectedItemChangedCommand {
            get {
                if (_selectedItemChangedCommand == null) {
                    _selectedItemChangedCommand = new RelayCommand<object>((param) => OnSelectedItemChangedCommand(param));
                }
                return _selectedItemChangedCommand;
            }
        }

        private ICommand _AddLevelModelCommand;
        public ICommand AddLevelModelCommand {
            get {
                if (_AddLevelModelCommand == null) {
                    _AddLevelModelCommand = new RelayCommand<object>((param) => OnAddLevelModelCommand(param));
                }
                return _AddLevelModelCommand;
            }
        }
        #endregion

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CHARTOFACC;
            ModuleTitle = Lang.typeCHARTOFACC_Core;
            TitleName = Lang.typeCHARTOFACC_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            if (NewSelectedLevel == null) {
                NewSelectedLevel = new LevelModel();
            }
            base.Preload();
        }

        public override void Run_DelCommand() {
            //if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.msgAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
            UcChartOfAccVM.GlCoaResult.wRecordState = 2;
            SaveData();
            base.Run_DelCommand();
            //}
        }

        public override bool Before_SaveCommand() {
            if (string.IsNullOrEmpty(UcChartOfAccVM.GlCoaResult.wAcctCode) || string.IsNullOrEmpty(UcChartOfAccVM.GlCoaResult.wParentAcctCode) || !"12345678".Contains(UcChartOfAccVM.GlCoaResult.wAcctGrp)) {
                ShowMessage(DialogType.Caution, Lang.global_msgAccountingCodeInvalid);
                return false;
            }
            UcChartOfAccVM.GlCoaResult.wRecordState = 1;
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            LoadData();
            OldSelectedLevelRowID = 0;
        }

        #endregion

        #region private functions
        private async void LoadData() {
            try {
                IsBusy = true;

                GetGlCoaLstRt _rt = new GetGlCoaLstRt() { };
                _rt.bPageNum = 1;
                _rt.bPageSize = int.MaxValue;


                GetGlCoaLstRp _c = await __repository.GetGlCoaLst(_rt);
                if (_c.msg == "OK") {
                    if (_c.wRecordCount > 0) {
                        GlCoaLstResult = new ObservableCollection<GetGlCoaLstResult>(_c.wLst);
                        //if (_spvm != null) {
                        //    _spvm.ShowShortSearchPanel();
                        //}
                    } else {
                        if (GlCoaLstResult != null) {
                            GlCoaLstResult.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }

                    if (ShowExpiredIsChecked == false) {
                        GlCoaLstResult = new ObservableCollection<GetGlCoaLstResult>(GlCoaLstResult.Where(w => !w.wIsExpired));
                    }
                    List<LevelZero> _lst = GlCoaLstResult.OrderByDescending(tb => tb.wEffectYearMth ?? "20990101").ThenByDescending(o => o.wEffectYearMth ?? "19000101").ThenBy(o => o.wSorting).Select(s => new LevelZero { RowID = s.RowID, ID = s.wAcctCode, AcctNo = s.wAcctNo, Level = s.wLevel, Name = s.wAcctName, EName = s.wAcctEName, ParentID = s.wParentAcctCode, Visible = false, ExpireStr = s.wExpireStr }).Where(w => w.Level == 0).ToList();

                    foreach (LevelZero _lv0 in _lst) {
                        _lv0.LevelOneList = GlCoaLstResult.OrderByDescending(tb => tb.wExpireYearMth ?? "20990101").ThenByDescending(o => o.wExpireYearMth ?? "19000101").ThenBy(o => o.wSorting).Select(s => new LevelOne { RowID = s.RowID, ID = s.wAcctCode, AcctNo = s.wAcctNo, Level = s.wLevel, Name = s.wAcctName, EName = s.wAcctEName, ParentID = s.wParentAcctCode, Visible = false, ExpireStr = s.wExpireStr }).Where(w => w.ParentID == _lv0.ID).ToList();
                        foreach (LevelOne _lv1 in _lv0.LevelOneList) {
                            _lv1.LevelTwoList = GlCoaLstResult.OrderByDescending(tb => tb.wExpireYearMth ?? "20990101").ThenByDescending(o => o.wEffectYearMth ?? "19000101").ThenBy(o => o.wSorting).Select(s => new LevelTwo { RowID = s.RowID, ID = s.wAcctCode, AcctNo = s.wAcctNo, Level = s.wLevel, Name = s.wAcctName, EName = s.wAcctEName, ParentID = s.wParentAcctCode, Visible = false, ExpireStr = s.wExpireStr }).Where(w => w.ParentID == _lv1.ID).ToList();
                            foreach (LevelTwo _lv2 in _lv1.LevelTwoList) {
                                _lv2.LevelThreeList = GlCoaLstResult.OrderByDescending(tb => tb.wExpireYearMth ?? "20990101").ThenByDescending(o => o.wEffectYearMth ?? "19000101").ThenBy(o => o.wSorting).Select(s => new LevelThree { RowID = s.RowID, ID = s.wAcctCode, AcctNo = s.wAcctNo, Level = s.wLevel, Name = s.wAcctName, EName = s.wAcctEName, ParentID = s.wParentAcctCode, Visible = false, ExpireStr = s.wExpireStr }).Where(w => w.ParentID == _lv2.ID).ToList();
                                foreach (LevelThree _lv3 in _lv2.LevelThreeList) {
                                    _lv3.LevelFourList = GlCoaLstResult.OrderByDescending(tb => tb.wExpireYearMth ?? "20990101").ThenByDescending(o => o.wEffectYearMth ?? "19000101").ThenBy(o => o.wSorting).Select(s => new LevelFour { RowID = s.RowID, ID = s.wAcctCode, AcctNo = s.wAcctNo, Level = s.wLevel, Name = s.wAcctName, EName = s.wAcctEName, ParentID = s.wParentAcctCode, Visible = false, ExpireStr = s.wExpireStr }).Where(w => w.ParentID == _lv3.ID).ToList();
                                }
                            }
                        }
                    }

                    Lv0Lst = _lst;
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                }

            } catch (Exception) {

                throw;

            } finally {
                IsBusy = false;
            }
        }

        private void OnSelectedItemChangedCommand(object _levelModel) {

            if (_levelModel != null && (_levelModel is LevelZero
                || _levelModel is LevelOne
                || _levelModel is LevelTwo
                || _levelModel is LevelThree
                || _levelModel is LevelFour)) {
                LevelModel _newSelectedLevelModel = _levelModel as LevelModel;
                if (_newSelectedLevelModel != null)
                    _newSelectedLevelModel.Visible = true;

                if (OldSelectedLevelRowID > 0 && Lv0Lst != null) {//查找上一個選中的節點，使得其visible為false
                    foreach (LevelZero _lv0 in Lv0Lst) {
                        if (_lv0.RowID == OldSelectedLevelRowID) {
                            _lv0.Visible = false;
                            break;
                        }

                        foreach (LevelOne _lv1 in _lv0.LevelOneList) {
                            if (_lv1.RowID == OldSelectedLevelRowID) {
                                _lv1.Visible = false;
                                break;
                            }

                            foreach (LevelTwo _lv2 in _lv1.LevelTwoList) {
                                if (_lv2.RowID == OldSelectedLevelRowID) {
                                    _lv2.Visible = false;
                                    break;
                                }
                                foreach (LevelThree _lv3 in _lv2.LevelThreeList) {
                                    if (_lv3.RowID == OldSelectedLevelRowID) {
                                        _lv3.Visible = false;
                                        break;
                                    }
                                    foreach (LevelFour _lv4 in _lv3.LevelFourList) {
                                        if (_lv4.RowID == OldSelectedLevelRowID) {
                                            _lv4.Visible = false;
                                            break;
                                        }
                                    }
                                }
                            }
                        }
                    }

                }

                OldSelectedLevelRowID = _newSelectedLevelModel.RowID;

                UcChartOfAccVM.GlCoaResult = GlCoaLstResult.Where(w => w.RowID == _newSelectedLevelModel.RowID).FirstOrDefault();
                //UcChartOfAccVM.SetData();
            }
        }

        private void OnAddLevelModelCommand(object _levelModel) {
            //if (_levelModel is LevelZero
            //    || _levelModel is LevelOne
            //    || _levelModel is LevelTwo
            //    || _levelModel is LevelThree
            //    || _levelModel is LevelFour) {
            //    LevelModel _obj = _levelModel as LevelModel;
            //    GetGlCoaLstResult _parentData = GlCoaLstResult.Where(w => w.RowID == _obj.RowID).FirstOrDefault();
            //    int _acctNo = 0;

            //    if (Int32.TryParse(_parentData.wAcctNo, out _acctNo))
            //        _acctNo += 1;
            //    GetGlCoaLstResult _data = new GetGlCoaLstResult {
            //        wAcctGrp = _parentData.wAcctGrp,
            //        wAcctNo = _acctNo.ToString(),
            //        wNormBal = _parentData.wNormBal,
            //        wParentAcctCode = _parentData.wAcctCode
            //    };

            //    if (_obj != null) {
            //        ModelBase _param = new ModelBase() { bData = _data };
            //        CreatePageChartOfAccDtl(_param);
            //    }
            //}
            Check_ActionCodeProcess("EDIT", new ModelBase() {
                bActionType = ActionType.EDIT,
                bData = _levelModel
            });
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            if (pParam.bData is LevelZero
                || pParam.bData is LevelOne
                || pParam.bData is LevelTwo
                || pParam.bData is LevelThree
                || pParam.bData is LevelFour) {
                LevelModel _obj = pParam.bData as LevelModel;
                GetGlCoaLstResult _parentData = GlCoaLstResult.Where(w => w.RowID == _obj.RowID).FirstOrDefault();
                int _acctNo = 0;

                if (Int32.TryParse(_parentData.wAcctNo, out _acctNo))
                    _acctNo += 1;
                GetGlCoaLstResult _data = new GetGlCoaLstResult {
                    wAcctGrp = _parentData.wAcctGrp,
                    wAcctNo = _acctNo.ToString(),
                    wNormBal = _parentData.wNormBal,
                    wParentAcctCode = _parentData.wAcctCode
                };

                if (_obj != null) {
                    ModelBase _param = new ModelBase() { bData = _data };
                    //CreatePageChartOfAccDtl(_param);
                    CreatePopup(typeof(ChartOfAccDtlView), string.Empty, _param, true, ActionType.INSERT);
                    //LoadData();
                }
            }
        }

        private void CreatePageChartOfAccDtl(ModelBase pParam) {
            CreatePage(typeof(ChartOfAccDtlView).Module.Name, typeof(ChartOfAccDtlView).FullName, ViewModelCode.CHARTOFACCDTL, pParam, pParam.bActionType);
        }

        private async void SaveData() {
            UcChartOfAccVM.SetAcctGrp();
            //UcChartOfAccVM.SetNormBal();
            UcChartOfAccVM.GlCoaResult.wUpdDt = Utils.Now;
            UcChartOfAccVM.GlCoaResult.wUpdBy = base.UpdateUserRid ?? 0;
            SetBaseRp _rtn = await __repository.SetGlCoa(new List<GetGlCoaLstResult>() { UcChartOfAccVM.GlCoaResult });
            if (_rtn.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                LoadData();
                OldSelectedLevelRowID = 0;
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            }
        }
        #endregion
    }
}
