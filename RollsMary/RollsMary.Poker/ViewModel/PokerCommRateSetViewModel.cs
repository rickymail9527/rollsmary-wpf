using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Poker.PokerService;
using RollsMary.Poker.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Poker.ViewModel {
    /// <summary>
    /// PokerCommRateSet
    /// </summary>
    public class PokerCommRateSetViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {

            if (_UcPagerVM != null) {

                _UcPagerVM.Cleanup();
            }

            if (UcUnderPagerVM != null) {

                UcUnderPagerVM.Cleanup();
            }

            if (_UcAgentCodeVM != null) {
                _UcAgentCodeVM.PropertyChanged -= _UcAgentCodeVM_PropertyChanged;
                _UcAgentCodeVM.Reset();
                _UcAgentCodeVM = null;
            }
            _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PokerCommRateSetViewModel>(TypeKey);

        }

        private IPokerRepository _repository;

        public PokerCommRateSetViewModel(IPokerRepository pRepository) { _repository = pRepository; }

        public override void Set_ViewModel() {


            FunctionCd = ViewModelCode.POKERCOMMRATESET;
            SetDtlTitleName(Lang.typePOKERCOMMRATESET_Core);
            ModuleTitle = Lang.typePOKERCOMMRATESET_Core;
            this.TitleName = Lang.typePOKERCOMMRATESET_Core;
            base.Set_ViewModel();
        }
        public override void Preload() {

            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }


        #region private

        private void getPageList() {

            EReturnPokerCommRateLst = new DataList<GetPokerCommRateByAgentCodeInResult>(PokerCommRateLst_Org.Skip((UcPagerVM.PageNum - 1) * UcPagerVM.PageSize).Take(UcPagerVM.PageSize));
        }



        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }


        private DataList<GetPokerCommRateByAgentCodeInResult> _PokerCommRateLst_Org = new DataList<GetPokerCommRateByAgentCodeInResult>();
        public DataList<GetPokerCommRateByAgentCodeInResult> PokerCommRateLst_Org {
            get { return _PokerCommRateLst_Org; }
            set {
                Set(() => PokerCommRateLst_Org, ref _PokerCommRateLst_Org, value);
            }
        }

        private DataList<GenPokerCommRateResult> _AgentLst = new DataList<GenPokerCommRateResult>();
        public DataList<GenPokerCommRateResult> AgentLst {
            get { return _AgentLst; }
            set {
                Set(() => AgentLst, ref _AgentLst, value);
            }
        }

        private DataList<GetPokerCommRateByAgentCodeInResult> _EReturnPokerCommRateLst = new DataList<GetPokerCommRateByAgentCodeInResult>();
        public DataList<GetPokerCommRateByAgentCodeInResult> EReturnPokerCommRateLst {
            get { return _EReturnPokerCommRateLst; }
            set {
                Set(() => EReturnPokerCommRateLst, ref _EReturnPokerCommRateLst, value);
            }
        }


        private DataList<GetPokerCommRateByAgentCodeInResult> _PokerCommRateLst = new DataList<GetPokerCommRateByAgentCodeInResult>();
        public DataList<GetPokerCommRateByAgentCodeInResult> PokerCommRateLst {
            get { return _PokerCommRateLst; }
            set {
                Set(() => PokerCommRateLst, ref _PokerCommRateLst, value);
            }
        }

        private DataList<GetPokerCommRateByAgentCodeInResult> _PokerCommRateLst_Old = new DataList<GetPokerCommRateByAgentCodeInResult>();
        public DataList<GetPokerCommRateByAgentCodeInResult> PokerCommRateLst_Old {
            get { return _PokerCommRateLst_Old; }
            set {
                Set(() => PokerCommRateLst_Old, ref _PokerCommRateLst_Old, value);
            }
        }

        private bool __isBusy_Agent;
        public bool IsBusy_Agent { get { return __isBusy_Agent; } set { Set(() => IsBusy_Agent, ref __isBusy_Agent, value); } }

        private bool __wSubsidiary;
        public bool wSubsidiary {
            get { return __wSubsidiary; }
            set {
                Set(() => wSubsidiary, ref __wSubsidiary, value);
            }
        }

        private decimal? __wDefalultDownLvlCommRate = 0;
        public decimal? wDefalultDownLvlCommRate {
            get { return __wDefalultDownLvlCommRate; }
            set {
                Set(() => wDefalultDownLvlCommRate, ref __wDefalultDownLvlCommRate, value);
            }
        }

        private decimal? __wUpLvlAgentCommRate = 0;
        public decimal? wUpLvlAgentCommRate {
            get { return __wUpLvlAgentCommRate; }
            set {
                Set(() => wUpLvlAgentCommRate, ref __wUpLvlAgentCommRate, value);
            }
        }

        private decimal? __wPokerSelfCommRate = 0;
        public decimal? wPokerSelfCommRate {
            get { return __wPokerSelfCommRate; }
            set {
                Set(() => wPokerSelfCommRate, ref __wPokerSelfCommRate, value);
            }
        }


        private decimal? __CashCommRate = 0;
        public decimal? CashCommRate {
            get { return __CashCommRate; }
            set {
                Set(() => CashCommRate, ref __CashCommRate, value);
            }
        }

        private decimal? __CashCommRateSys = decimal.Parse(SysInfo.mSysTable.Where(m => m.wItemCode == "POKER_CASH_COMMRATE").Select(s => s.wValue).FirstOrDefault());
        public decimal? CashCommRateSys {
            get { return __CashCommRateSys; }
            set {
                Set(() => CashCommRateSys, ref __CashCommRateSys, value);
            }
        }

        private string __wUpLvlAgentCName;
        public string wUpLvlAgentCName {
            get { return __wUpLvlAgentCName; }
            set {
                Set(() => wUpLvlAgentCName, ref __wUpLvlAgentCName, value);
            }
        }

        private bool __IsSetToReadOnly = false;
        public bool IsSetToReadOnly {
            get { return __IsSetToReadOnly; }
            set {
                Set(() => IsSetToReadOnly, ref __IsSetToReadOnly, value);
            }
        }


        private RollsMary.Base.ViewModel.UserControls.UcAgentViewModel _UcAgentCodeVM;
        public RollsMary.Base.ViewModel.UserControls.UcAgentViewModel UcAgentCodeVM {
            get {
                //Load when using control
                if (_UcAgentCodeVM == null) {
                    _UcAgentCodeVM = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                    _UcAgentCodeVM.IncludeTerminate = "I";
                    _UcAgentCodeVM.PropertyChanged += _UcAgentCodeVM_PropertyChanged;
                }
                return _UcAgentCodeVM;
            }
        }
        #endregion


        #region uc
        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {

                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    //戶口
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.AgentCode,
                        pSeq = 1,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    //YearMth
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Date,
                        pSeq = 2,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pDateIsShowDate = false,
                        pDateIsShowYearMth = true
                    });

                }
                return _spvm;

            }
        }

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

        private UcPagerViewModel _UcUnderPagerVM;

        public UcPagerViewModel UcUnderPagerVM {
            get {
                if (_UcUnderPagerVM == null) {
                    _UcUnderPagerVM = new UcPagerViewModel();

                }
                return _UcUnderPagerVM;
            }
        }

        #endregion


        #region Command

        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
            }
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();

            _UcPagerVM.PageSize = 20;
            LoadData(true);

            base.Run_SearchCommand();
        }

        public override bool Before_SaveCommand() {

            if (wUpLvlAgentCommRate <= 0) {
                //var __MaxCommRate = (decimal)0.02;
                //var __Count = EReturnPokerCommRateLst.Where(x => x.CommRate / 100 > __MaxCommRate).ToList().Count();
                //if (__Count > 0) {
                ShowMessage(DialogType.Caution, Lang.poker_msgCommRateCanNotMoreThan2_);
                return false;
                //}
            }

            if (wUpLvlAgentCommRate > 2) {
                //var __MaxCommRate = (decimal)0.02;
                //var __Count = EReturnPokerCommRateLst.Where(x => x.CommRate / 100 > __MaxCommRate).ToList().Count();
                //if (__Count > 0) {
                ShowMessage(DialogType.Caution, Lang.poker_msgCommRateCanNotMoreThan2_);
                return false;
                //}
            }

            if (EReturnPokerCommRateLst.Count() > 0) {
                var __MaxCommRate = wUpLvlAgentCommRate;
                var __Count = EReturnPokerCommRateLst.Where(x => x.CommRate > __MaxCommRate).ToList().Count();
                if (__Count > 0) {
                    ShowMessage(DialogType.Caution, Lang.poker_msgCommRateCanNotMoreThanLv3);
                    return false;
                }
            }


            if (wDefalultDownLvlCommRate > wUpLvlAgentCommRate) {
                ShowMessage(DialogType.Caution, Lang.CannotExceedPokerUpLvlCommRate);
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        private ICommand _LoadAgentCommand;
        public ICommand LoadAgentCommand {
            get {
                if (_LoadAgentCommand == null) {
                    _LoadAgentCommand = new RelayCommand(() => Load_Agent());
                }
                return _LoadAgentCommand;
            }
        }

        private ICommand _AddAgentCommand;
        public ICommand AddAgentCommand {
            get {
                if (_AddAgentCommand == null) {
                    _AddAgentCommand = new RelayCommand<object>((param) => AddAgent(param));
                }
                return _AddAgentCommand;
            }
        }

        private ICommand _RemoveAgentCommand;
        public ICommand RemoveAgentCommand {
            get {
                if (_RemoveAgentCommand == null) {
                    _RemoveAgentCommand = new RelayCommand<GetPokerCommRateByAgentCodeInResult>((param) => RemoveAgent(param));
                }
                return _RemoveAgentCommand;
            }
        }

        private ICommand _PokerSelfCommRateChgCommand;
        public ICommand PokerSelfCommRateChgCommand {
            get {
                if (_PokerSelfCommRateChgCommand == null) {
                    _PokerSelfCommRateChgCommand = new RelayCommand(() => OnCalOutCommRateCommand());
                }
                return _PokerSelfCommRateChgCommand;
            }
        }

        private void OnCalOutCommRateCommand() {
            wPokerSelfCommRate = wUpLvlAgentCommRate - wDefalultDownLvlCommRate;
            CashCommRate = CashCommRateSys - wUpLvlAgentCommRate;
        }

        private void RemoveAgent(GetPokerCommRateByAgentCodeInResult pItem) {
            try {
                EReturnPokerCommRateLst.Remove(pItem);
                AgentLst.Add(new GenPokerCommRateResult() {
                    RowID = 0,
                    AgentCodeIn = pItem.AgentCodeIn,
                    AgentCode_Display = pItem.AgentCode_Display,
                    CName = pItem.CName,
                    CommRate = 0,
                    YearMth = _spvm.UcDateVM.wYearMth,
                    RecStatus = pItem.RecStatus.ToString(),
                    UpdBy = (int)pItem.UpdBy,
                    UpdByCName = pItem.UpdByCName,
                    UpdDT = pItem.UpdDT,
                    CrtBy = (int)pItem.CrtBy,
                    CrtTimestamp = pItem.CrtTimestamp,
                    RecordState = "I"
                });

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }
        #endregion

        #region Private Function
        private async void LoadData(bool search = false) {
            IsBusy = true;
            try {
                int pageSize = _UcPagerVM.PageSize;
                int pageNum = _UcPagerVM.PageNum - 1;
                GetPokerCommRateByAgentCodeInRt rt = new GetPokerCommRateByAgentCodeInRt() { };

                if (search) {
                    rt.pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;
                    rt.pYearMth = _spvm.UcDateVM.wYearMth;
                }

                if (SearchPanelVM != null)
                    SearchPanelVM.ShowShortSearchPanel();

                GetPokerCommRateByAgentCodeInRp _rtn = new GetPokerCommRateByAgentCodeInRp();
                _rtn = await _repository.GetPokerCommRateByAgentCodeInAsync(rt);

                if (_rtn.wLst != null && _rtn.wLst.Count() > 0) {
                    PokerCommRateLst_Org = new DataList<GetPokerCommRateByAgentCodeInResult>(_rtn.wLst);
                    PokerCommRateLst = new DataList<GetPokerCommRateByAgentCodeInResult>(_rtn.wLst);
                    EReturnPokerCommRateLst = new DataList<GetPokerCommRateByAgentCodeInResult>(_rtn.wLst.Skip(pageNum * pageSize).Take(pageSize));

                    if (_rtn.wRecordCount > 0) {
                        if (_rtn.wLst.Where(q => q.AgentCodeIn == _spvm.UcAgentCodeVM.wAgentCodeIn).FirstOrDefault() != null && _spvm.UcDateVM.wYearMth != null) {
                            GetPokerCommRateByAgentCodeInResult _upLvlAgent = _rtn.wLst.Where(q => q.AgentCodeIn == _spvm.UcAgentCodeVM.wAgentCodeIn && q.YearMth == _spvm.UcDateVM.wYearMth).FirstOrDefault();
                            EReturnPokerCommRateLst.Remove(_upLvlAgent);
                            wDefalultDownLvlCommRate = _upLvlAgent.DefalultDownLvlCommRate;
                            wUpLvlAgentCommRate = _upLvlAgent.CommRate;
                            wUpLvlAgentCName = _upLvlAgent.CName;
                            wPokerSelfCommRate = _upLvlAgent.CommRate - _upLvlAgent.DefalultDownLvlCommRate;
                            CashCommRate = CashCommRateSys - _upLvlAgent.CommRate;
                        } else {
                            wDefalultDownLvlCommRate = 0;
                            wUpLvlAgentCommRate = 0;
                            wPokerSelfCommRate = 0;
                            CashCommRate = CashCommRateSys;
                            wUpLvlAgentCName = !string.IsNullOrEmpty(_spvm.UcAgentCodeVM.wAgentCName) ? _spvm.UcAgentCodeVM.wAgentCName : "";
                        }


                        _UcPagerVM.RecordCount = _rtn.wLst.Count();
                    } else {

                        PokerCommRateLst_Org = new DataList<GetPokerCommRateByAgentCodeInResult>();
                        PokerCommRateLst = new DataList<GetPokerCommRateByAgentCodeInResult>();
                        EReturnPokerCommRateLst = new DataList<GetPokerCommRateByAgentCodeInResult>();
                        wDefalultDownLvlCommRate = 0;
                        wUpLvlAgentCommRate = 0;
                        wUpLvlAgentCName = !string.IsNullOrEmpty(_spvm.UcAgentCodeVM.wAgentCName) ? _spvm.UcAgentCodeVM.wAgentCName : "";

                        _UcPagerVM.RecordCount = 0;
                    }

                    Set_CommandEnable(CommandLst.SaveCommand, true, false);
                } else if (_rtn.wLst != null && _rtn.wLst.Count() == 0) {
                    ShowMessage(DialogType.Information, Lang.txtNoData);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError);
                }


            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + ex.Message);

            } finally {
                IsBusy = false;
            }

        }

        private async void SaveData() {
            try {
                IsBusy = true;

                SetPokerCommSetRp __SetPokerCommSetRp = new SetPokerCommSetRp();
                SetPokerCommSetRt __SetPokerCommSetRt = new SetPokerCommSetRt();
                List<PokerCommSetItem> __TempData = new List<PokerCommSetItem>();

                GetPokerCommRateByAgentCodeInRt __rt = new GetPokerCommRateByAgentCodeInRt();
                __rt.pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;
                __rt.pYearMth = _spvm.UcDateVM.wYearMth;
                GetPokerCommRateByAgentCodeInRp _rtn = new GetPokerCommRateByAgentCodeInRp();
                _rtn = await _repository.GetPokerCommRateByAgentCodeInAsync(__rt);

                if (_rtn.wLst != null) {
                    PokerCommRateLst_Old = new DataList<GetPokerCommRateByAgentCodeInResult>(_rtn.wLst);
                    if (PokerCommRateLst_Old.Where(m => m.AgentCodeIn == _spvm.UcAgentCodeVM.wAgentCodeIn && m.YearMth == _spvm.UcDateVM.wYearMth).FirstOrDefault() != null) {
                        GetPokerCommRateByAgentCodeInResult _upLvlAgent = PokerCommRateLst_Old.Where(m => m.AgentCodeIn == _spvm.UcAgentCodeVM.wAgentCodeIn && m.YearMth == _spvm.UcDateVM.wYearMth).FirstOrDefault();
                        __TempData.Add(new PokerCommSetItem() {
                            RowID = _upLvlAgent.RowID,
                            AgentCodeIn = _upLvlAgent.AgentCodeIn,
                            CommRate = wUpLvlAgentCommRate,
                            YearMth = _upLvlAgent.YearMth,
                            RecStatus = _upLvlAgent.RecStatus.ToString(),
                            UpdBy = base.UpdateUserRid,
                            UpdDT = DateTime.Now,
                            CrtBy = _upLvlAgent.CrtBy,
                            CrtTimestamp = _upLvlAgent.CrtTimestamp,
                            DefalultDownLvlCommRate = wDefalultDownLvlCommRate,
                            RecordState = "U"
                        });
                    } else {
                        __TempData.Add(new PokerCommSetItem() {
                            RowID = 0,
                            AgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn,
                            CommRate = wUpLvlAgentCommRate,
                            YearMth = _spvm.UcDateVM.wYearMth,
                            RecStatus = "A",
                            UpdBy = base.UpdateUserRid,
                            UpdDT = DateTime.Now,
                            CrtBy = base.UpdateUserRid,
                            CrtTimestamp = DateTime.Now,
                            DefalultDownLvlCommRate = wDefalultDownLvlCommRate,
                            RecordState = "I"
                        });
                    }

                    foreach (GetPokerCommRateByAgentCodeInResult item in EReturnPokerCommRateLst) {
                        if (item.RowID == 0 && item.CommRate > 0) {
                            __TempData.Add(new PokerCommSetItem() {
                                RowID = 0,
                                AgentCodeIn = item.AgentCodeIn,
                                CommRate = item.CommRate,
                                YearMth = item.YearMth,
                                RecStatus = item.RecStatus.ToString(),
                                UpdBy = base.UpdateUserRid,
                                UpdDT = DateTime.Now,
                                CrtBy = base.UpdateUserRid,
                                CrtTimestamp = DateTime.Now,
                                DefalultDownLvlCommRate = 0,
                                RecordState = "I"
                            });
                        } else if (item.CommRate != PokerCommRateLst_Old.Where(m => m.RowID == item.RowID).FirstOrDefault().CommRate) {
                            __TempData.Add(new PokerCommSetItem() {
                                RowID = item.RowID,
                                AgentCodeIn = item.AgentCodeIn,
                                CommRate = item.CommRate,
                                YearMth = item.YearMth,
                                RecStatus = item.RecStatus.ToString(),
                                UpdBy = base.UpdateUserRid,
                                UpdDT = DateTime.Now,
                                CrtBy = item.CrtBy,
                                CrtTimestamp = item.CrtTimestamp,
                                DefalultDownLvlCommRate = 0,
                                RecordState = "U"
                            });
                        }
                    }
                    __SetPokerCommSetRt.bMainCompNo = LoginInfo.wCompNo;
                    __SetPokerCommSetRt.bNonceToken = null;
                    __SetPokerCommSetRt.pLst = __TempData.ToArray();

                    __SetPokerCommSetRp = await _repository.SetPokerCommSetAsync(__SetPokerCommSetRt);
                    Run_SearchCommand();

                    if (__SetPokerCommSetRp.msg == "OK") {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        base.Run_CloseCommand(true);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + __SetPokerCommSetRp.msg);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError);
                }

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
            } finally {
                IsBusy = false;
            }


            Run_CloseCommand(PopupResultType.Success);
        }


        private void _UcAgentCodeVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    if (!string.IsNullOrEmpty(UcAgentCodeVM.wAgentCodeIn)) {
                        Load_Agent();
                    }
                    break;
            }
        }

        private void Load_Agent() {
            try {
                IsBusy_Agent = true;
                GenPokerCommRateRt rt = new GenPokerCommRateRt() { };
                GenPokerCommRateRp rp = new GenPokerCommRateRp();
                rt.pAgentCodeIn = _UcAgentCodeVM.wAgentCodeIn;
                rt.pYearMth = _spvm.UcDateVM.wYearMth;
                rt.pIncludeDownLv = wSubsidiary ? "Y" : "N";

                rp = _repository.GenPokerCommRate(rt);
                if (rp.wLst != null) {
                    if (rp.wLst != null) {
                        AgentLst = new DataList<GenPokerCommRateResult>(rp.wLst);
                    } else {
                        if (AgentLst != null)
                            AgentLst.Clear();
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                }
            } finally {
                IsBusy_Agent = false;
            }
        }

        private void AddAgent(object pItem) {
            var _r = pItem as GenPokerCommRateResult;
            try {
                if (EReturnPokerCommRateLst.Where(q => q.AgentCodeIn == _r.AgentCodeIn).Any() || _r.AgentCodeIn == _spvm.UcAgentCodeVM.wAgentCodeIn) {
                    ShowMessage(DialogType.Caution, Lang.msgRecordIsOverlayed);
                } else {
                    //  StaffFollowDtlList.Add();
                    EReturnPokerCommRateLst.Add(new GetPokerCommRateByAgentCodeInResult() {
                        RowID = 0,
                        AgentCodeIn = _r.AgentCodeIn,
                        AgentCode_Display = _r.AgentCode_Display,
                        CName = _r.CName,
                        CommRate = _r.CommRate,
                        YearMth = _spvm.UcDateVM.wYearMth,
                        RecStatus = Convert.ToChar(_r.RecStatus),
                        UpdBy = base.UpdateUserRid ?? 0,
                        UpdByCName = _r.UpdByCName,
                        UpdDT = DateTime.UtcNow.AddHours(8),
                        CrtBy = base.UpdateUserRid ?? 0,
                        CrtTimestamp = DateTime.UtcNow.AddHours(8),
                        RecordState = "I"
                    });
                    AgentLst.Remove(AgentLst.FirstOrDefault(m => m.AgentCodeIn == _r.AgentCodeIn));
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }
        }

        #endregion

        #region Data Binding
        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {

                    } else {
                        getPageList();
                    }
                    break;
            }
        }

        void _UcUnderPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {

                    }
                    break;
            }
        }




        #endregion


    }


}
