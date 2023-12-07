using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Service;
using RollsMary.Marketing.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Marketing.ViewModel {
    public class TripLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TripLstViewModel>(TypeKey);
        }

        private IMarketingRepository _repository;

        public TripLstViewModel(IMarketingRepository pRepository) {
            _repository = pRepository;
            ShowNameColumnCommand = new RelayCommand(OnShowNameColumnCommand);
        }


        #region "getters and setters"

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

                    //日期
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.DateTimePeriod,
                        pDatePeriod_txtDatePeriod = Lang.wDateTime,
                        pVisibility = true,
                        pSeq = 2,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    //標題
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pText_Text = Lang.wTripTitle, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });

                    //場館
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList1,
                        pVisibility = true,
                        pSeq = 4,
                        pUcList_ItemList = Share.Global.OptionLst.LocationGrpLst.OptionsAll,
                        pUcList_ItemListName = Lang.wLocationGrp,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pParentPanel = ParentPanel.NormalPanel
                    });

                    //狀態
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.UcList2,
                        pVisibility = true,
                        pSeq = 5,
                        pUcList_ItemList = Share.Global.OptionLst.TripStatusLst.OptionsAll,
                        pUcList_ItemListName = Lang.global_txtStatus,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    InitControl();

                }
                return _spvm;
            }

        }

        private ObservableCollection<GetTripListResult> _TripListResult;
        public ObservableCollection<GetTripListResult> TripListResult {
            get { return _TripListResult; }
            set { Set(() => TripListResult, ref _TripListResult, value); }
        }

        private MDContactNotesModel _MDContactNotes;
        public MDContactNotesModel MDContactNotes {
            get { return _MDContactNotes; }
            set { Set(() => MDContactNotes, ref _MDContactNotes, value); }
        }

        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PageSize = 20;
                    _UcPagerVM.PageNum = 1;
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        #endregion "getters and setters"

        #region "Command"
        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bRowID = -1, bActionType = ActionType.INSERT, bPageActionType = "I" };
            if (FunctionCd == ViewModelCode.TRIPLST) {
                CreatePageTripDtl(_param);
            } else {
                CreatePopupTripDtl(_param);
                // CreatePopup(typeof(TripDtlView).Module.Name, typeof(TripDtlView).FullName, "PLACE_TRIPDTL", _param, true, ActionType.INSERT);
            }

            base.Run_AddCommand();
        }

        //Grid Command
        private ICommand _EditGrid;
        public ICommand EditGrid {
            get {
                if (_EditGrid == null) {
                    _EditGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return _EditGrid;
            }
        }

        private ICommand _SelectCommand;
        public ICommand SelectCommand {
            get {
                if (_SelectCommand == null) {
                    _SelectCommand = new RelayCommand<GetTripListResult>(OnSelectCommand);
                }
                return _SelectCommand;
            }
        }

        public RelayCommand ShowNameColumnCommand { get; private set; }

        private bool __VisNameColumn = false;

        public bool VisNameColumn {
            get { return __VisNameColumn; }
            set { Set(() => VisNameColumn, ref __VisNameColumn, value); }
        }


        #endregion "Command"

        #region "public function"
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.TRIPLST;
            TitleName = Lang.txtTripLst;
            base.Set_ViewModel();
        }

        public override void Preload() {

            if (ParamIn != null && ParamIn.bFunctionCd == "PLACE_TRIPLST") {
                FunctionCd = ViewModelCode.PLACE_TRIPLST;
                if (ParamIn.bData is MDContactNotesModel) {
                    MDContactNotes = (MDContactNotesModel)ParamIn.bData;
                    if (MDContactNotes != null) {
                        _spvm.UcAgentCodeVM.wAgentCodeIn = MDContactNotes.pAgentCodeIn;
                        _spvm.UcList1VM.SelectedValue = MDContactNotes.pLocationGrp;
                    }

                }

                base.Set_ViewModel();
            }

            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            LoadData();

            base.Run_SearchCommand();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            if (pActionType == "SEARCH_SECRET" && pFunctionCd == ViewModelCode.TRIPLST) {
                if (pParam.bType == "ShowNameColumn") {
                    VisNameColumn = true;
                    return;
                }
            }

            if (FunctionCd == ViewModelCode.TRIPLST) {
                CreatePageTripDtl(pParam);
            } else {
                CreatePopupTripDtl(pParam);
                //CreatePopup(typeof(TripDtlView).Module.Name, typeof(TripDtlView).FullName, "PLACE_TRIPDTL", pParam, true, ActionType.UPDATE);
            }

        }

        public override void Run_ResetCommand() {
            InitControl();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }
        #endregion "public function"

        #region "private function"

        private async void LoadData() {
            try {
                GetTripListRt _rt = new GetTripListRt {
                    bPageNum = _UcPagerVM.PageNum,
                    bPageSize = _UcPagerVM.PageSize,
                    pAgentCodeIn = (_spvm.UcAgentCodeVM != null) ? _spvm.UcAgentCodeVM.wAgentCodeIn : null,
                    pTripTitle = _spvm.wText1,
                    pStatus = Convert.ToChar(_spvm.UcList2VM.SelectedValue),
                    pFromDateTime = _spvm.UcDateTimePeriodVM.wFmDate,
                    pToDateTime = _spvm.UcDateTimePeriodVM.wToDate,
                    pLocationGrp = _spvm.UcList1VM.SelectedValue,
                    pLineGrp = LoginInfo.wLineGrp,
                    bSort = _UcPagerVM.SortParam
                };
                GetTripListRp _rp = await _repository.GetTripList(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        TripListResult = new ObservableCollection<GetTripListResult>(_rp.wLst);
                        _UcPagerVM.RecordCount = TripListResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }

                        if (FunctionCd == ViewModelCode.PLACE_TRIPLST) {
                            if (ParamIn.bData is MDContactNotesModel) {
                                MDContactNotes = (MDContactNotesModel)ParamIn.bData;
                                TripListResult.ToList().Where(r => r.wAgentCodeIn == MDContactNotes.pAgentCodeIn && r.wLocationGrp == MDContactNotes.pLocationGrp && (r.wStatus == 'O' || r.wStatus == 'A')).ToList().ForEach(r => r.wIsShowBtnSelect = "Y");
                            }

                        }

                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (TripListResult != null) {
                            TripListResult.Clear();
                        }
                        ShowMessage(DialogType.Error, Lang.global_msgNoRecord);
                    }

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (System.Exception _ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _ex.Message);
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

        private void EditData(object pRecord) {
            ModelBase _param = new ModelBase() { bRowID = ((GetTripListResult)pRecord).RowID, bActionType = ActionType.UPDATE, bPageActionType = "U" };
            Check_ActionCodeProcess("EDIT", _param);
        }

        private void CreatePageTripDtl(ModelBase pParam) {
            CreatePage(typeof(TripDtlView).Module.Name, typeof(TripDtlView).FullName, ViewModelCode.TRIPDTL, pParam, pParam.bActionType);
        }

        private void CreatePopupTripDtl(ModelBase pParam) {
            if (pParam != null) {
                pParam.bFunctionCd = "PLACE_TRIPDTL";
            }
            Messenger.Default.Register<PopupReturnMessage>(this, "PLACE_TRIPDTL", m => {
                Messenger.Default.Unregister<PopupReturnMessage>(this, "PLACE_TRIPDTL");
                if (m.pResult == PopupResultType.Success) {
                    LoadData();
                }
            });

            CreatePopup(typeof(TripDtlView).Module.Name, typeof(TripDtlView).FullName, "PLACE_TRIPDTL", pParam, true, ActionType.INSERT);

        }


        private void OnSelectCommand(GetTripListResult pParam) {
            if (pParam != null) {
                ParamOut = new RollsMary.Share.Models.MDContactNotesModel() { wStartDateTime = pParam.wStartDateTime, wEndDateTime = pParam.wEndDateTime, wTripTitle = pParam.wTripTitle, wRemark = pParam.wRemark };
                PopupClose(true);
            }

        }
        private void InitControl() {
            _spvm.UcAgentCodeVM.Reset();
            _spvm.UcDateTimePeriodVM.Reset();
            _spvm.wText1 = "";
            _spvm.UcList1VM.SelectedItem = _spvm.UcList1VM.ItemList == null ? null : _spvm.UcList1VM.ItemList.Where(s => s.Key == "").FirstOrDefault();
            _spvm.UcList2VM.SelectedItem = _spvm.UcList2VM.ItemList == null ? null : _spvm.UcList2VM.ItemList.Where(s => s.Key == " ").FirstOrDefault();
        }



        private void OnShowNameColumnCommand() {

            if (!VisNameColumn) {

                SearchStr = "MD - 行程管理 - 中文名字";
                Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase { bFunctionCd = ViewModelCode.TRIPLST, bType = "ShowNameColumn" }, ViewModelCode.TRIPLST);

                SearchStr = "";

            }
        }

        #endregion "private function"
    }
}
