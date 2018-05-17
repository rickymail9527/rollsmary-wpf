using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Others.OthersService;
using RollsMary.Others.Service;
using RollsMary.Others.View;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Others.ViewModel {
    public class EventLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<EventLstViewModel>(TypeKey);
        }

        #region private properties
        private IOthersRepository _repository;
        #endregion

        #region Constructor
        public EventLstViewModel(IOthersRepository repository) {
            _repository = repository;
        }
        #endregion

        #region getters and setters
        private ObservableCollection<GetEventResult> __EventResult;
        public ObservableCollection<GetEventResult> EventResult { get { return __EventResult; } set { Set(() => EventResult, ref __EventResult, value); } }

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 1, pText_Text = Lang.wName, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 2, pUcList_ItemListName = Lang.wDept, pUcList_ItemList = Share.Global.OptionLst.DepartmentLst.OptionsAll, pUcList_ShowType = UcListShowType.ComboBox, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pDate_DateText = Lang.txtEventDate, pDateIsShowYearMth = false, pDateIsShowDate = true });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList2, pSeq = 4, pUcList_ItemListName = Lang.wStatus, pUcList_ItemList = Share.Global.OptionLst.ActiveStatusLst.Options, pUcList_ShowType = UcListShowType.ListBox, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });

                }
                return _spvm;
            }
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
        #endregion

        #region Command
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
            FunctionCd = ViewModelCode.EVENTLST;
            ModuleTitle = Lang.typeEVENTLST_Core;
            TitleName = Lang.typeEVENTLST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        //Command Function
        //Just override the command which you use.
        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bRowID = -1, bActionType = ActionType.INSERT };
            CreatePageEventDtl(_param);
            base.Run_AddCommand();
        }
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
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        #endregion

        #region private Function

        private async void LoadData() {
            IsBusy = true;
            try {

                GetEventRt _rt = new GetEventRt() { pName = SearchPanelVM.wText1, pDeptRid = SearchPanelVM.UcList1VM.KeyID, pEventDate = SearchPanelVM.UcDateVM.wDate, pStatus = SearchPanelVM.UcList2VM.Key, bPageNum = _UcPagerVM.PageNum, bPageSize = _UcPagerVM.PageSize };
                GetEventRp _u = await _repository.GetEventAsync(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        EventResult = new ObservableCollection<GetEventResult>(_u.wLst);
                        _UcPagerVM.RecordCount = EventResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (EventResult != null)
                            EventResult.Clear();

                        _UcPagerVM.RecordCount = 0;
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private void EditData(object pRecord) {
            Check_ActionCodeProcess("EDIT", new ModelBase() { bData = pRecord, bActionType = ActionType.EDIT, bRowID = ((GetEventResult)pRecord).RowID });
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            CreatePageEventDtl(pParam);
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

        private void CreatePageEventDtl(ModelBase pParam) {

            CreatePage(typeof(EventDtlView).Module.Name, typeof(EventDtlView).FullName, ViewModelCode.EVENTDTL, pParam, pParam.bActionType);

        }
        #endregion
    }
}
