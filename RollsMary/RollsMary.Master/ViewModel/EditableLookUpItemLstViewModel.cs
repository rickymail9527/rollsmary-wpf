using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Master.MasterService;
using RollsMary.Master.Model;
using RollsMary.Master.Service;
using RollsMary.Master.View;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Controls;
using System.Windows.Input;

namespace RollsMary.Master.ViewModel {
    public class EditableLookUpItemLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<EditableLookUpItemLstViewModel>(TypeKey);
        }

        private MasterRepository _repository = new MasterRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.EDITABLELOOKUPITEMLST;
            base.TitleName = Lang.txtEditableLookUpItemLst;
            //@@ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        private List<Option> GetTypes() {
            var typeResult = _repository.GetEditableLookUpItemTypes();

            if ((typeResult?.wRecordCount ?? 0) > 0) {
                var typeLst = typeResult.wLst;
                var typeOptLst = new List<Option>();
                foreach (var item in typeLst) {
                    typeOptLst.Add(new Option() { Key = item.RecCode, Title = item.Title });
                }
                return typeOptLst;
            } else {
                return null;
            }
        }

        private ObservableCollection<GetEditableLookUpItemResult> _EditableLookUpItemResult;
        public ObservableCollection<GetEditableLookUpItemResult> EditableLookUpItemResult { get { return _EditableLookUpItemResult; } set { Set(() => EditableLookUpItemResult, ref _EditableLookUpItemResult, value); } }

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = GetTypes(), pUcList_ItemListName = Lang.txtType, pUcList_SelectionMode = SelectionMode.Multiple });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text1, pSeq = 2, pText_Text = Lang.txtLookUpItemRecCode, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text2, pSeq = 3, pText_Text = Lang.txtLookUpItemTitle, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList2, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.SUNERPLookUpItem.LookUpItemRecStatusLst.OptionsAll, pUcList_ItemListName = Lang.txtStatus, pUcList_ShowType = UcListShowType.ComboBox });
                }
                return _spvm;
            }
        }

        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PageSize = 15;
                    _UcPagerVM.PageNum = 1;
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        #region Command
        //Just override the command which you use.
        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
            }
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new EditUsrMessage() { RowId = -1, bActionType = ActionType.INSERT, pActionType = 'I' };
            CreatePageUsrDtl(_param);
            base.Run_AddCommand();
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

        //Grid Command
        private ICommand _editGrid;
        public ICommand EditGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return _editGrid;
            }
        }
        #endregion
        #region Function

        private async void LoadData() {
            IsBusy = true;
            try {
                GetEditableLookUpItemRt _rt = new GetEditableLookUpItemRt() {
                    pRecTypes = string.Join("|", _spvm.UcList1VM.ItemList.Where(q => q.IsSelected == true).Select(s => s.Key)),
                    pRecCodeKeywords = _spvm.wText1,
                    pTitleKeywords = _spvm.wText2,
                    pRecStatus = _spvm.UcList2VM.Key.Length == 0 ? (char?)null : char.Parse(_spvm.UcList2VM.Key),
                    pSort = _UcPagerVM.SortParam,
                    pPageNum = _UcPagerVM.PageNum,
                    pPageSize = _UcPagerVM.PageSize
                };
                GetEditableLookUpItemRp _u = await _repository.GetEditableLookUpItem(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount != null && _u.wRecordCount > 0) {
                        EditableLookUpItemResult = new ObservableCollection<GetEditableLookUpItemResult>(_u.wLst);
                        _UcPagerVM.RecordCount = _u.wLst.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (_spvm != null) {
                            _spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (EditableLookUpItemResult != null)
                            EditableLookUpItemResult.Clear();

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
            Check_ActionCodeProcess("EDIT", new ModelBase() { bRowID = ((GetEditableLookUpItemResult)pRecord).RowID, bActionType = ActionType.EDIT });
        }

        private void CreatePageUsrDtl(ModelBase pParam) {
            CreatePage(typeof(EditableLookUpItemDtlView).Module.Name, typeof(EditableLookUpItemDtlView).FullName, "DEPARTMENTDTL", pParam, pParam.bActionType);
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            CreatePage(typeof(EditableLookUpItemDtlView).Module.Name, typeof(EditableLookUpItemDtlView).FullName, ViewModelCode.DEPARTMENTDTL, pParam, pParam.bActionType);
        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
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
        #endregion


    }
}