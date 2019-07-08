using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Others.OthersService;
using RollsMary.Others.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Models.SUNERP_EX;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;



namespace RollsMary.Others.ViewModel {
    public class RemittanceTranExchangeViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RemittanceTranExchangeViewModel>(TypeKey);
        }

        #region private properties
        private IOthersRepository _repository = new OthersRepository();
        #endregion private properties

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.SUNERP_REMITTANCE_EXCHNAGE;
            ModuleTitle = Lang.typeREMITTANCETRANLST_Core;
            TitleName = Lang.typeREMITTANCETRANLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {

            Run_SearchCommand();
            base.Preload();
        }

        #region getters and setters



        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    //戶口，日期，類型 

                    _spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.Company,
                            pSeq = 1,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pCompIsShowCurrCode = false,
                            pCompIsShowLocation = false,
                            pCompIsShowAllCompany = true,
                            pCompIsShowBPlayCompany = false,
                            pCompIsShowComp = false
                        });


                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.DateTimePeriod, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = Share.Global.OptionLst.Remittance.RecStatusExchangeOptLst.Options, pUcList_ItemListName = Lang.wTradingStatus });

                    _spvm.UcList1VM.SelectedValue = "A";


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

        private ObservableCollection<GetRemittanceTranExchangeHeaderModel> _RemittanceTranExchangeListResult;
        public ObservableCollection<GetRemittanceTranExchangeHeaderModel> RemittanceTranExchangeListResult {
            get { return _RemittanceTranExchangeListResult; }
            set { Set(() => RemittanceTranExchangeListResult, ref _RemittanceTranExchangeListResult, value); }
        }
                 

        #endregion

        #region command

        private RelayCommand<object> __ShowSubCommand;
        public RelayCommand<object> ShowSubCommand {
            get {
                if (__ShowSubCommand == null) {
                    __ShowSubCommand = new RelayCommand<object>((param) => OnShowSub(param));
                }
                return __ShowSubCommand;
            }
        }

        #endregion

        #region function

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();


            return base.Before_SearchCommand();
        }
        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();
                    }
                    break;
            }
        }

        
        //public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
        //    switch (pFunctionCd) {
        //        case "REMITTANCETRANLST":
        //            break;
            
        //    }
        //}

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {

        

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }



        private async void LoadData() {

            IsBusy = true;
            try {
                GetRemittanceTranExchangeRt _rt = new GetRemittanceTranExchangeRt() { };
                _rt.pCageCodeIn = (FunctionCd == ViewModelCode.REMITTANCETRANLST ? _spvm.UcCompanyVM.wCageCodeIn : LoginInfo.wCageCodeIn);
                _rt.pFmDT = (_spvm.UcDateTimePeriodVM != null) ? _spvm.UcDateTimePeriodVM.wFmDateTime : null;
                _rt.pToDT = (_spvm.UcDateTimePeriodVM != null) ? _spvm.UcDateTimePeriodVM.wToDateTime : null;
                _rt.pRecStatus = (_spvm.UcList1VM != null && _spvm.UcList1VM.SelectedItem != null) ? _spvm.UcList1VM.SelectedItem.Key : "A"; ;
                _rt.pageNum = _UcPagerVM.PageNum;
                _rt.pageSize = _UcPagerVM.PageSize;


                GetRemittanceTranExchangeRp _u = _repository.GetRemittanceTranExchange(_rt);

                if (_u.msg == "OK" && _u.wLst.Count() > 0) {
                    RemittanceTranExchangeListResult = new ObservableCollection<GetRemittanceTranExchangeHeaderModel>() {};


                    List<GetRemittanceTranExchangeHeaderModel> result = _u.wLst.GroupBy(g => g.BatchUUID)
                        .Select(s => new GetRemittanceTranExchangeHeaderModel {
                            BatchUUID = s.First().BatchUUID,
                            UpdByMapCName = s.First().UpdByMapCName,
                            AuthByMapCName = s.First().AuthByMapCName,
                            UpdByExchangeCName = s.First().UpdByExchangeCName,
                            AuthByExchangeCName = s.First().AuthByExchangeCName,
                            UpdDtExchange = s.First().UpdDtExchange,
                            RecStatusExchange = s.First().RecStatusExchange,
                            Amt_CR = s.Where(c => c.TranType == "CR").Sum(c => c.Amt),
                            Amt_CS = s.Where(c => c.TranType == "CS").Sum(c => c.Amt),
                        }).ToList();

                    foreach (var item in result) {
                        item.SubList = new List<GetRemittanceTranExchangeModel>(_u.wLst.Where(q => q.BatchUUID == item.BatchUUID));
                        RemittanceTranExchangeListResult.Add(item);
                    }

                }

            } finally {
                IsBusy = false;
            }

        }

        private void OnShowSub(object pData) {
            var selectedItem = ((GetRemittanceTranExchangeHeaderModel)pData);
            selectedItem.wIsSelected = !((GetRemittanceTranExchangeHeaderModel)pData).wIsSelected;
        }

        #endregion
    }
}
