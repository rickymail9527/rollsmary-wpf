using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;

using RollsMary.Base.ViewModel;
using RollsMary.Base.Model;
using RollsMary.Share.Global;
using RollsMary.Share.Helper;
using RollsMary.Share.Resources;
using RollsMary.Store.View;
using RollsMary.Store.Service;
using RollsMary.Store.StoreService;

using System.Collections.ObjectModel;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Store.ViewModel {
    public class ChipTranBLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        private StoreRepository _repository = new StoreRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CHIPTRAN_B_LST;
            ModuleTitle = "ChipTran B Lst";

            TitleName = Lang.txtChipTranB;
            base.Set_ViewModel();
        }

        private ObservableCollection<GetChipTranResult> _ChipTranResult;
        public ObservableCollection<GetChipTranResult> ChipTranResult { get { return _ChipTranResult; } set { Set(() => ChipTranResult, ref _ChipTranResult, value); } }

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel();
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { 
                        pControl = SearchControl.Company
                        , pSeq = 1, pVisibility = true
                        , pParentPanel = ParentPanel.NormalPanel
                        , pCompIsShowAllLocation = false });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { 
                        pControl = SearchControl.DateTimePeriod
                        , pSeq = 2, pVisibility = true
                        , pParentPanel = ParentPanel.NormalPanel
                    });
                    /*
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList1,
                        pSeq = 3, pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = Share.Global.OptionLst.CurrCodeLst.Options,
                        pUcList_ShowType = UcListShowType.ListBox,
                        pUcList_ItemListName = "123"
                    });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList2,
                        pSeq = 4, pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = Share.Global.OptionLst.CurrCodeLst.Options,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pUcList_ItemListName = "456"
                    });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Text1,
                        pSeq = 5, pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pText_Type = TextType.UPPER,
                        pText_Text = "AAA"
                    });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Text2,
                        pSeq = 6, pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pText_Type = TextType.LOWER,
                        pText_Text = "BBB"
                    });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.CheckBox1,
                        pSeq = 7, pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pCheckBox_Text = "CCC"
                    });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.CheckBox2,
                        pSeq = 8, pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pCheckBox_Text = "DDD"
                    });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.DateShift,
                        pSeq = 9, pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pDateShift_Text = "EEEE"
                    });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList4,
                        pSeq = 10, pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pUcList_ItemList = Share.Global.OptionLst.CurrCodeLst.Options,
                        pUcList_ShowType = UcListShowType.ListBox,
                        pUcList_ItemListName = "456"
                    }); 
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcIntRange,
                        pSeq = 1, pVisibility = true,
                        pParentPanel = ParentPanel.AdvPanel,
                        pUcIntRange_Text = "689"
                    });
                    */
               
                }
                return _spvm; 
            }
        }

        //Command Function
        //Just override the command which you use.
        public override void Run_ResetCommand() {
            _spvm.Reset();
            base.Run_ResetCommand();
        }
        public override void Run_SearchCommand() {
            //Set_Transfer(new Share.Models.TransferModel(), true);
            LoadData();
            base.Run_SearchCommand();
        }
        public override void Run_AddCommand() {
            //CreatePopup("RollsMary.Store.dll", "RollsMary.Store.View.FinancialCentreView", "FINANCIALCENTRE_RTN", new FinancialCentreModel { wAgentCodeIn = "1000048718", pShowType = FincncialCentreShowType.CHIPB }, true);
            CreatePopup(typeof(FinancialCentreView), "FINANCIALCENTRE_RTN", new FinancialCentreModel { pShowType = FincncialCentreShowType.CHIPB }, true);
            base.Run_AddCommand();
        }


        //Grid Command
        //private ICommand _editGrid;
        //public ICommand editGrid {
        //    get {
        //        if (_editGrid == null) {
        //            _editGrid = new RelayCommand<object>((param) => EditData(param));
        //        }
        //        return _editGrid; 
        //    }
        //}

        #region Function
        private async void LoadData() {
            IsBusy = true;
            GetChipTranRp _u = await _repository.GetChipTranAsync(new GetChipTranRt() { 
                pAgentCodeIn = string.Empty
                , pLocation = _spvm.UcCompanyVM.wLocation
                , pCompNo = _spvm.UcCompanyVM.wCompNo
                , pCurrCode = _spvm.UcCompanyVM.wCurrCode
                , pFmDate = _spvm.UcDateTimePeriodVM.wFmDateTime
                , pToDate = _spvm.UcDateTimePeriodVM.wToDateTime
                , pType = 'B'
                , pStatus = 'O'});

            if (_u.wRecordCount > 0) {
                ChipTranResult = new ObservableCollection<GetChipTranResult>(_u.wLst);
            } else {
                if (ChipTranResult != null)
                    ChipTranResult.Clear();

                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
            }
            IsBusy = false;
        }
        private void EditData(object pRecord) {
            //Check_ActionCodeProcess("EDIT", new EditCompanyMessage() { RowId = ((GetCompanyResult)pRecord).RowID });
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            //Messenger.Default.Send<FunctionMessage>(new FunctionMessage() {
            //    pLibraryName = typeof(CompanyDtl).Module.Name,
            //    pNamespace = typeof(CompanyDtl).FullName,
            //    pMenuFunctionCd = "COMPANYDTL",
            //    pParentTypeKey = TypeKey,
            //    pParam = pParam
            //});
            // Popup View
            //CreatePopup(typeof(CompanyDtl), "COMPANYDTL_RTN", pParam,true);
        }

        #endregion

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            _spvm.Cleanup();
            base.Cleanup();
        }

        
    }
}