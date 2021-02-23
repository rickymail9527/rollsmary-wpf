using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Rolling.RollingService;
using RollsMary.Rolling.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Rolling.ViewModel {
    public class RollTranTBLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RollTranTBLstViewModel>(TypeKey);
        }

        private RollingRepository _repository = new RollingRepository();
        private ObservableCollection<GetCustomerTelbRollingResult> __RollTranTBListTot;
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROLLTRANTBLST;
            //@@ModuleTitle = Lang.typeRollTranTBLst_Core;

            this.TitleName = Lang.typeRollTranTBLst_Core;
            base.Set_ViewModel();
        }

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pSeq = 2, pVisibility = true, pCompIsShowAllCompany = true, pParentPanel = ParentPanel.NormalPanel });
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.txtTelbCust });
                }

                _spvm.UcCompanyVM.IsShowAllCompany = true;
                _spvm.UcCompanyVM.IsShowAllLocation = _spvm.UcCompanyVM.IsShowComp = _spvm.UcCompanyVM.IsShowCurrCode = _spvm.UcCompanyVM.IsShowLocation = false;
                _spvm.UcCompanyVM.IsShowDropDownComp = true;
                _spvm.UcCompanyVM.wCompNo = 0;

                return _spvm;
            }
        }

        private UcPagerViewModel __ucPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel();
                    __ucPagerVM.PropertyChanged += __ucPagerVM_PropertyChanged;
                }
                return __ucPagerVM;
            }
        }

        private ObservableCollection<GetCustomerTelbRollingResult> __RollTranTBList;
        public ObservableCollection<GetCustomerTelbRollingResult> RollTranTBList {
            get { return __RollTranTBList; }
            set { Set(() => RollTranTBList, ref __RollTranTBList, value); }
        }

        public override void Preload() {
            __ucPagerVM.PageNum = 1;
            base.Preload();
        }

        #region ICommand
        public override void Run_ResetCommand() {
            _spvm.Reset();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            __PageAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            LoadData();
            base.Run_SearchCommand();
        }
        #endregion

        #region Function
        void __ucPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadByPage();
                    }
                    break;
            }
        }

        private async void LoadData() {
            IsBusy = true;
            try {

                if (RollTranTBList != null)
                    RollTranTBList.Clear();

                GetRollTranTBListRt _rt = new GetRollTranTBListRt();
                _rt.pCompNo = _spvm.UcCompanyVM.wCompNo;
                _rt.bCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn;
                _rt.pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;
                _rt.pCust_TB = _spvm.wText1;

                GetRollTranTBListRp _rp = await _repository.GetTbRollingAsync(_rt);

                if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                    __RollTranTBListTot = new ObservableCollection<GetCustomerTelbRollingResult>(_rp.wLst);
                    UcPagerVM.RecordCount = _rp.wRecordCount ?? 0;
                    UcPagerVM.PageNum = 1;

                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }
                } else {

                    if (RollTranTBList != null)
                        RollTranTBList.Clear();

                    UcPagerVM.RecordCount = 0;
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } finally {
                IsBusy = false;
            }
        }

        private void LoadByPage() {
            if (__RollTranTBListTot == null)
                return;

            //Load新頁
            //List<GetCustomerTelbRollingResult> _temp = __RollTranTBListTot.Skip(UcPagerVM.PageSize * (UcPagerVM.PageNum - 1)).Take(UcPagerVM.PageSize).ToList();
            //RollTranTBList = new ObservableCollection<GetCustomerTelbRollingResult>(_temp);
        }
        #endregion
    }
}
