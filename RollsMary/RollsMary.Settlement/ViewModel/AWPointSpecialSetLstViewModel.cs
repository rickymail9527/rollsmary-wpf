using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Settlement.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Settlement.ViewModel {
    public class AWPointSpecialSetLstViewModel : ViewModelBase {
        public override void Cleanup() {
            if (_spvm != null) {
                _spvm.Cleanup();
            }

            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AWPointSpecialSetLstViewModel>(TypeKey);
        }

        #region properties

        private ISettlementRepository __repository = new SettlementRepository();

        #endregion

        #region public function

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.AGENTWYNNPOINTSPECIALSETLST;
            TitleName = Lang.typeAGENTWYNNPOINTSPECIALSETLST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            //LoadData();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            UcPagerVM.PageNum = 1;
            LoadData();
            base.Run_SearchCommand();
        }

        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();

            }
            _UcPagerVM.Run_ResetCommand();
            SearchPanelVM.UcDateTimePeriodVM.Reset();
            //LoadData();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override void Run_AddCommand() {
            CreatePopup(typeof(AWPointSpecialSetDtlView),
                "",
                new ModelBase() { bActionType = ActionType.INSERT },
                true,
                ActionType.INSERT);
            base.Run_AddCommand();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            ActionType _actionType = (ActionType)Enum.Parse(typeof(ActionType), pActionType);
            switch (_actionType) {
                case ActionType.EDIT:
                    CreatePopup(typeof(AWPointSpecialSetDtlView),
                        "",
                       pParam,
                       true,
                       ActionType.INSERT);
                    break;
                default:
                    break;
            }
            base.px_ProcessAction(pFunctionCd, pActionType, pParam);
        }

        //public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
        //    //LoadData();
        //    if (pFunctionCd == ViewModelCode.AGENTWYNNPOINTSPECIALSETDTL) {
        //        Run_Base_Command(CommandLst.SearchCommand);
        //    }
        //}


        #endregion public function

        #region getter and setter
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(FunctionCd) {
                        //搜索框 
                        SearchPanelModel = new List<SearchPanelModel>()
                    };
                    //種類
                    List<Option> options0 = new List<Option> {
                        new Option(){Key="",Title = Lang.txtAgentWynnPointSpecialSet}
                    };
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList2,
                        pVisibility = true,
                        pSeq = 1,
                        pUcList_ItemListName = Lang.wType,
                        pUcList_ItemList = options0,
                        pParentPanel = ParentPanel.NormalPanel

                    });
                    //戶口
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.AgentCode,
                        pVisibility = true,
                        pSeq = 2,
                        pAgentCode_Text = Lang.global_txtAgent,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    //狀態
                    List<Option> options1 = new List<Option> {
                        new Option() {Key = "",Title = Lang.global_txtAll},
                        new Option() { Key = "ACTIVE", Title = Lang.typeStatus_ACTIVE },
                        new Option() { Key = "EXPIRED", Title = Lang.typeStatus_EXPIRED },
                        new Option() { Key = "CANCEL", Title = Lang.typeStatus_CANCEL }
                    };
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList1,
                        pVisibility = true,
                        pSeq = 3,
                        pUcList_ItemListName = Lang.wStatus,
                        pUcList_ItemList = options1,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    //時間
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.DateTimePeriod,
                        pVisibility = true,
                        pSeq = 4,
                        pDatePeriod_txtDatePeriod = Lang.wDate,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    _spvm.UcDateTimePeriodVM.Reset();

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



        private ObservableCollection<GetAgentWynnPointSpecialSetLstResult> _AgentWynnPointSpecialSetLst;
        public ObservableCollection<GetAgentWynnPointSpecialSetLstResult> AgentWynnPointSpecialSetLst {
            get {
                return _AgentWynnPointSpecialSetLst;
            }
            set {
                Set(() => AgentWynnPointSpecialSetLst, ref _AgentWynnPointSpecialSetLst, value);
            }
        }

        #endregion

        #region icommand

        private ICommand _EditCommand;

        public AWPointSpecialSetLstViewModel() {
            Messenger.Default.Register<MessengerAction>(this, OnReladData);
        }

        public ICommand EditCommand {
            get {
                if (_EditCommand == null) {
                    _EditCommand = new RelayCommand<GetAgentWynnPointSpecialSetLstResult>(OnEditData);
                }
                return _EditCommand;
            }
        }

        #endregion icommand

        #region private function
        //load data
        private async void LoadData() {
            IsBusy = true;
            try {
                GetAgentWynnPointSpecialSetLstRt _rt = new GetAgentWynnPointSpecialSetLstRt {
                    pAgentCodeIn = SearchPanelVM.UcAgentCodeVM.wAgentCodeIn != null ? SearchPanelVM.UcAgentCodeVM.wAgentCodeIn : "",
                    pCompNo = LoginInfo.wCompNo,
                    pRecStatus = SearchPanelVM.UcList1VM.SelectedItem.Key,
                    pFDate = SearchPanelVM.UcDateTimePeriodVM.wFmDate,
                    pTDate = SearchPanelVM.UcDateTimePeriodVM.wToDate,
                    bPageNum = _UcPagerVM.PageNum,
                    bPageSize = _UcPagerVM.PageSize,
                    bSort = _UcPagerVM.SortParam
                };
                GetAgentWynnPointSpecialSetLstRp _u = await __repository.GetAgentWynnPointSpecialSetLst(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        AgentWynnPointSpecialSetLst = new ObservableCollection<GetAgentWynnPointSpecialSetLstResult>(_u.wAWPoint_SpecialSetLst);
                        _UcPagerVM.RecordCount = _u.wAWPoint_SpecialSetLst.Select(x => x.RecordCount).FirstOrDefault() ?? 0;
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        if (AgentWynnPointSpecialSetLst != null) {
                            AgentWynnPointSpecialSetLst.Clear();
                        }
                        _UcPagerVM.RecordCount = 0;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                    if (AgentWynnPointSpecialSetLst != null) {
                        AgentWynnPointSpecialSetLst.Clear();
                    }
                    _UcPagerVM.RecordCount = 0;
                }

            } finally {
                IsBusy = false;
            }
        }


        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();
                    }
                    break;
            }
        }

        private void OnEditData(GetAgentWynnPointSpecialSetLstResult obj) {
            Check_ActionCodeProcess(ActionType.EDIT.ToString(), new ModelBase { bData = obj, bRowID = obj.RowID });
        }


        private void OnReladData(MessengerAction pMessage) {
            if (pMessage == MessengerAction.RETURN_REFRESH) {
                LoadData();
            }
        }


        # endregion


    }
}

