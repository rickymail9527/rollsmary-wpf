using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Settlement.Model;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Settlement.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Windows.Input;

namespace RollsMary.Settlement.ViewModel {
    public class BonusPointsLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_spvm != null) {
                _spvm.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BonusPointsLstViewModel>(TypeKey);
        }

        #region private properties
        private ISettlementRepository _repository;
        #endregion

        #region Constructor
        public BonusPointsLstViewModel(ISettlementRepository repository) {
            _repository = repository;
        }
        #endregion

        #region getters and setters
        private ObservableCollection<GetBonusPointsResult> _BonusPointsResult;
        public ObservableCollection<GetBonusPointsResult> BonusPointsResult {
            get { return _BonusPointsResult; }
            set { Set(() => BonusPointsResult, ref _BonusPointsResult, value); }
        }

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    //戶口， 输入期
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDateIsShowYearMth = true, pDateIsShowDate = false });
                    _spvm.UcAgentCodeVM.wAgentCodeText = Lang.global_txtAgent;
                    _spvm.UcDateVM.wYearMth = LoginInfo.wYearMth;
                    _spvm.UcDateVM.wYearMthText = Lang.txtInputPeriod;
                }
                return _spvm;
            }
        }

        private int _TxtRecordCount = 0;
        public int TxtRecordCount {
            get { return _TxtRecordCount; }
            set {
                Set(() => TxtRecordCount, ref _TxtRecordCount, value);
            }
        }
        #endregion

        #region ICommand
        //Grid Command
        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return _editGrid;
            }
        }
        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.BONUSPOINTSLST;
            //@@ModuleTitle = Lang.typeBONUSPOINTSLST_Core;
            TitleName = Lang.typeBONUSPOINTSLST_Core;
            base.Set_ViewModel();
        }
        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            __PageAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            LoadData();
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new EditSettleItemMessage() { RowId = -1, bActionType = ActionType.INSERT, pActionType = 'I' };
            CreatePageBonusPointsDtl(_param);
            base.Run_AddCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetBonusPointsResult>(pListView);
        //}

        #endregion

        #region private function
        private async void LoadData() {
            try {

                IsBusy = true;
                GetBonusPointsRt _rt = new GetBonusPointsRt() { };
                _rt.pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;
                //_rt.pa = _spvm.UcAgentCodeVM.wAgentCName;
                _rt.pYearMth = _spvm.UcDateVM.wYearMth;
                _rt.pLineGrp = LoginInfo.wLineGrp; //2017 - 05 - 15 R#30577 加上wLineGrp處理
                GetBonusPointsRp _c = await _repository.GetBonusPoints(_rt);
                if (_c.msg == "OK") {
                    if (_c.wRecordCount > 0) {
                        BonusPointsResult = new ObservableCollection<GetBonusPointsResult>(_c.wLst);
                        //_UcPagerVM.RecordCount = BonusPointsResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        TxtRecordCount = _c.wRecordCount ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        //_UcPagerVM.RecordCount = 0;
                        if (BonusPointsResult != null) {
                            BonusPointsResult.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                }

            } catch {
            } finally {
                IsBusy = false;
            }
        }

        private void EditData(object pRecord) {
            Check_ActionCodeProcess("EDIT", new EditSettleItemMessage() { RowId = ((GetBonusPointsResult)pRecord).RowID, pActionType = 'U', bActionType = ActionType.EDIT });

        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            CreatePageBonusPointsDtl(pParam);
        }

        private void CreatePageBonusPointsDtl(ModelBase pParam) {

            CreatePage(typeof(BonusPointsDtlView).Module.Name, typeof(BonusPointsDtlView).FullName, ViewModelCode.BONUSPOINTSDTL, pParam, pParam.bActionType);

        }
        #endregion
    }
}
