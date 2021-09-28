using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.Store.Service;
using RollsMary.Store.StoreService;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Store.ViewModel {
    public class CapitalTranIOURefLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            __spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CapitalTranIOURefLstViewModel>(TypeKey);
        }

        private StoreRepository __repository = new StoreRepository();
        private string __type = "F";
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CAPITALTRAN_F_LST;
            ModuleTitle = "";

            base.Set_ViewModel();
        }
        public override void Preload() {
            if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_F_DTL)
                __type = "F";
            else if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_FF_DTL)
                __type = "FF";
            else if (((ModelBase)ParamIn).bFunctionCd.ToString() == ViewModelCode.CAPITALTRAN_FY_DTL)
                __type = "FY";
            base.Preload();

            if (ParamIn.bData != null) {
                var obj = ParamIn.bData as GetCapitalTran_Store_RowIDResult;
                SearchPanelVM.UcAgentCodeVM.wAgentCodeIn = obj.wAgentCodeIn;
                SearchPanelVM.wText1 = obj.wIOURefNo;
                if (!String.IsNullOrWhiteSpace(obj.wAgentCodeIn) || !String.IsNullOrWhiteSpace(obj.wIOURefNo)) {
                    Run_Base_Command(CommandLst.SearchCommand);
                }
            }
        }

        private ObservableCollection<GetIOU_OSListResult> __IOU_OSListResult;
        public ObservableCollection<GetIOU_OSListResult> IOU_OSListResult { get { return __IOU_OSListResult; } set { Set(() => IOU_OSListResult, ref __IOU_OSListResult, value); } }

        //Search Panel Binding
        private SearchPanelViewModel __spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pSeq = 1,
                        pVisibility = true,
                        pControl = SearchControl.AgentCode,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    __spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pSeq = 2,
                        pControl = SearchControl.Text1,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pText_Text = Lang.txtIOURefNo
                    });
                    //__spvm.SearchPanelModel.Add(new SearchPanelModel {
                    //    pControl = SearchControl.Company
                    //    ,
                    //    pSeq = 2,
                    //    pVisibility = true
                    //    ,
                    //    pParentPanel = ParentPanel.NormalPanel
                    //    ,
                    //    pCompIsShowAllLocation = false
                    //});
                    //__spvm.SearchPanelModel.Add(new SearchPanelModel {
                    //    pControl = SearchControl.DateTimePeriod
                    //    ,
                    //    pSeq = 3,
                    //    pVisibility = true
                    //    ,
                    //    pParentPanel = ParentPanel.NormalPanel
                    //});
                    //__spvm.SearchPanelModel.Add(new SearchPanelModel {
                    //    pSeq = 4,
                    //    pControl = SearchControl.Text1,
                    //    pVisibility = true,
                    //    pParentPanel = ParentPanel.AdvPanel,
                    //    pText_Text = Lang.global_txtName
                    //});
                }
                return __spvm;
            }
        }

        private char __capitalType;
        public char capitalType {
            get { return __capitalType; }
            set {
                Set(() => capitalType, ref __capitalType, value);
            }
        }

        //Command Function
        //Just override the command which you use.
        public override void Run_ResetCommand() {
            __spvm.Reset();
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            __PageAgentCodeIn = __spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            //Set_Transfer(new Share.Models.TransferModel(), true);
            //LoadData();
            SearchStr_Org = __spvm.GetSearchStr();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetIOU_OSListResult>(pListView);
        //}

        //Grid Command
        private ICommand __selectGrid;
        public ICommand selectGrid {
            get {
                if (__selectGrid == null) {
                    __selectGrid = new RelayCommand<object>((param) => SelectData(param));
                }
                return __selectGrid;
            }
        }

        #region Function
        private async void LoadData() {
            try {
                IsBusy = true;
                GetIOU_OSListRp _u = await __repository.GetIOU_OSListAsync(new GetIOU_OSListRt() {
                    pCompNo = 0,
                    pCageCodeIn = "",
                    pAgentCodeIn = __spvm.UcAgentCodeVM.wAgentCodeIn,
                    pDnAgentCodeIn = __spvm.UcAgentCodeVM.wAgentCodeIn,
                    pIncludeSpecial = __type == "F" ? "N" : "Y",
                    pMType = __type == "F" ? "IOU" : __type == "FY" ? "Y" : "F",
                    pLocationGrp = LoginInfo.wCompLocationGrp,
                    pIsExpire = "Y",
                    pWithRefNo = SearchPanelVM.wText1,
                    bPageNum = _UcPagerVM.PageNum,
                    bPageSize = _UcPagerVM.PageSize
                });
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        IOU_OSListResult = new ObservableCollection<GetIOU_OSListResult>(_u.wLst);
                        _UcPagerVM.RecordCount = IOU_OSListResult.Count();
                    } else {
                        if (IOU_OSListResult != null)
                            IOU_OSListResult.Clear();

                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private void SelectData(object pRecord) {
            ParamOut = new Model.IOURefModel() { IOURefData = (GetIOU_OSListResult)pRecord };
            PopupClose(true);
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
        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != __spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();
                    }
                    break;
            }
        }

        #endregion


    }
}