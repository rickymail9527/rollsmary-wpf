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
using System.Linq;
using System.Threading.Tasks;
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

            EReturnPokerCommRateLst = new DataList<GenPokerCommRateResult>(PokerCommRateLst_Org.Skip((UcPagerVM.PageNum - 1) * UcPagerVM.PageSize).Take(UcPagerVM.PageSize));
        }



        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }


        private DataList<GenPokerCommRateResult> _PokerCommRateLst_Org = new DataList<GenPokerCommRateResult>();
        public DataList<GenPokerCommRateResult> PokerCommRateLst_Org {
            get { return _PokerCommRateLst_Org; }
            set {
                Set(() => PokerCommRateLst_Org, ref _PokerCommRateLst_Org, value);
            }
        }


        private DataList<GenPokerCommRateResult> _EReturnPokerCommRateLst = new DataList<GenPokerCommRateResult>();
        public DataList<GenPokerCommRateResult> EReturnPokerCommRateLst {
            get { return _EReturnPokerCommRateLst; }
            set {
                Set(() => EReturnPokerCommRateLst, ref _EReturnPokerCommRateLst, value);
            }
        }


        private DataList<GenPokerCommRateResult> _PokerCommRateLst = new DataList<GenPokerCommRateResult>();
        public DataList<GenPokerCommRateResult> PokerCommRateLst {
            get { return _PokerCommRateLst; }
            set {
                Set(() => PokerCommRateLst, ref _PokerCommRateLst, value);
            }
        }

        private DataList<GenPokerCommRateResult> _PokerCommRateLst_Old = new DataList<GenPokerCommRateResult>();
        public DataList<GenPokerCommRateResult> PokerCommRateLst_Old {
            get { return _PokerCommRateLst_Old; }
            set {
                Set(() => PokerCommRateLst_Old, ref _PokerCommRateLst_Old, value);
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

            if (EReturnPokerCommRateLst.Count() > 0) {
                var __MaxCommRate = (decimal)0.02;
                var __Count = EReturnPokerCommRateLst.Where(x => x.CommRate / 100 > __MaxCommRate).ToList().Count();
                if (__Count > 0) {
                    ShowMessage(DialogType.Caution, Lang.poker_msgCommRateCanNotMoreThan2_);
                    return false;
                }
            }

            if (EReturnPokerCommRateLst.Count() > 0) {
                var __MaxCommRate = EReturnPokerCommRateLst.Where(x => x.AgentCodeIn == _spvm.UcAgentCodeVM.wAgentCodeIn).ToList().FirstOrDefault() != null ? EReturnPokerCommRateLst.Where(x => x.AgentCodeIn == _spvm.UcAgentCodeVM.wAgentCodeIn).ToList().FirstOrDefault().CommRate : 0;
                var __Count = EReturnPokerCommRateLst.Where(x => x.CommRate > __MaxCommRate).ToList().Count();
                if (__Count > 0) {
                    ShowMessage(DialogType.Caution, Lang.poker_msgCommRateCanNotMoreThanLv3);
                    return false;
                }
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        #endregion

        #region Private Function
        private async void LoadData(bool search = false) {
            IsBusy = true;
            try {
                int pageSize = _UcPagerVM.PageSize;
                int pageNum = _UcPagerVM.PageNum - 1;
                GenPokerCommRateRt rt = new GenPokerCommRateRt() { };

                if (search) {
                    rt.pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;
                    rt.pYearMth = _spvm.UcDateVM.wYearMth;
                }

                if (SearchPanelVM != null)
                    SearchPanelVM.ShowShortSearchPanel();

                var _Task_GenPokerCommRateLst = Task.Run(() => _repository.GenPokerCommRateAsync(rt));
                await Task.WhenAll(_Task_GenPokerCommRateLst);
                if (_Task_GenPokerCommRateLst.Result.wRecordCount > 0) {

                    PokerCommRateLst_Org = new DataList<GenPokerCommRateResult>(_Task_GenPokerCommRateLst.Result.wLst);
                    PokerCommRateLst = new DataList<GenPokerCommRateResult>(_Task_GenPokerCommRateLst.Result.wLst);
                    EReturnPokerCommRateLst = new DataList<GenPokerCommRateResult>(_Task_GenPokerCommRateLst.Result.wLst.Skip(pageNum * pageSize).Take(pageSize));
                    _UcPagerVM.RecordCount = _Task_GenPokerCommRateLst.Result.wLst.Count();
                } else {

                    PokerCommRateLst_Org = new DataList<GenPokerCommRateResult>();
                    PokerCommRateLst = new DataList<GenPokerCommRateResult>();
                    EReturnPokerCommRateLst = new DataList<GenPokerCommRateResult>();

                    _UcPagerVM.RecordCount = 0;
                }

                Set_CommandEnable(CommandLst.SaveCommand, true, false);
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

                GenPokerCommRateRt __GenPokerCommRateRt = new GenPokerCommRateRt();
                __GenPokerCommRateRt.pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;
                __GenPokerCommRateRt.pYearMth = _spvm.UcDateVM.wYearMth;

                var _Task_GenPokerCommRateLst = Task.Run(() => _repository.GenPokerCommRateAsync(__GenPokerCommRateRt));

                List<PokerCommSetItem> __TempData = new List<PokerCommSetItem>();

                PokerCommRateLst_Old = new DataList<GenPokerCommRateResult>(_Task_GenPokerCommRateLst.Result.wLst);

                foreach (GenPokerCommRateResult item in EReturnPokerCommRateLst) {
                    if (item.RowID == 0 && item.CommRate > 0) {
                        __TempData.Add(new PokerCommSetItem() {
                            RowID = 0,
                            AgentCodeIn = item.AgentCodeIn,
                            CommRate = item.CommRate,
                            YearMth = item.YearMth,
                            RecStatus = item.RecStatus,
                            UpdBy = base.UpdateUserRid,
                            UpdDT = DateTime.Now,
                            CrtBy = base.UpdateUserRid,
                            CrtTimestamp = DateTime.Now,
                            RecordState = "I"
                        });
                    } else {
                        if (item.CommRate != PokerCommRateLst_Old.Where(m => m.RowID == item.RowID).FirstOrDefault().CommRate) {
                            __TempData.Add(new PokerCommSetItem() {
                                RowID = item.RowID,
                                AgentCodeIn = item.AgentCodeIn,
                                CommRate = item.CommRate,
                                YearMth = item.YearMth,
                                RecStatus = item.RecStatus,
                                UpdBy = base.UpdateUserRid,
                                UpdDT = DateTime.Now,
                                CrtBy = item.CrtBy,
                                CrtTimestamp = item.CrtTimestamp,
                                RecordState = "U"
                            });
                        }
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

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
            } finally {
                IsBusy = false;
            }


            Run_CloseCommand(PopupResultType.Success);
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
