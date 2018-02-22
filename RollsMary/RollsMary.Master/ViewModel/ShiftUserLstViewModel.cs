using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Master.MasterService;
using RollsMary.Master.Service;
using RollsMary.Master.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Master.ViewModel {
    public class ShiftUserLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ShiftUserLstViewModel>(TypeKey);
        }

        private MasterRepository _repository = new MasterRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SHIFTUSERLST;
            TitleName = Lang.typeSHIFTUSERLST_Core;
            //@@ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }

        public override void Preload() {

            if (base.MenuFunctionCd == ViewModelCode.OPERATESHIFTUSERLST) {
                //營運當值員工
                FunctionCd = ViewModelCode.OPERATESHIFTUSERLST;
                wHeaderTitle = Lang.typeOPERATESHIFTUSERLST_Core;
                this.TitleName = Lang.typeOPERATESHIFTUSERLST_Core;
                txtColumnName = Lang.wLocationGrpName;
            } else {
                //當值員工
                FunctionCd = ViewModelCode.SHIFTUSERLST;
                wHeaderTitle = Lang.typeSHIFTUSERLST_Core;
                this.TitleName = Lang.typeSHIFTUSERLST_Core;
                txtColumnName = Lang.txtCompName;
            }

            InitSearchPanel(base.MenuFunctionCd == ViewModelCode.OPERATESHIFTUSERLST);

            Run_Base_Command(CommandLst.SearchCommand);
        }

        private ObservableCollection<GetShiftUserLstResult> __ShiftUserLstResult;
        public ObservableCollection<GetShiftUserLstResult> ShiftUserLstResult { get { return __ShiftUserLstResult; } set { Set(() => ShiftUserLstResult, ref __ShiftUserLstResult, value); } }

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Company,
                        pSeq = 1,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pCompIsShowAllLocation = false,
                        pCompIsShowCurrCode = false
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList2,
                        pSeq = 1,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = OpLocationGrpLst,
                        pUcList_ItemListName = Lang.wLocationGrp,
                        pUcList_ShowType = UcListShowType.ComboBox
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.DateTimePeriod,
                        pSeq = 2,
                        pVisibility = true,
                        pDatePeriod_IsShowDateShift = false,
                        pDatePeriod_IsShowTime = false,
                        pParentPanel = ParentPanel.NormalPanel
                    });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList1,
                        pSeq = 3,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = Share.Global.OptionLst.DepartmentLst.OptionsAll,
                        pUcList_ItemListName = Lang.global_txtDept,
                        pUcList_ShowType = UcListShowType.ComboBox
                    });

                    _spvm.UcDateTimePeriodVM.wFmDateTime = LoginInfo.wInputDate;
                    _spvm.UcDateTimePeriodVM.wToDateTime = ((DateTime)LoginInfo.wInputDate).AddDays(7).AddSeconds(-1);
                    _spvm.UcList1VM.SelectedValue = LoginInfo.wDept;
                    _spvm.UcList1VM.wIsEnabled = true;
                }
                return _spvm;
            }
        }

        private string __wHeaderTitle;
        public string wHeaderTitle {
            get { return __wHeaderTitle; }
            set { Set(() => wHeaderTitle, ref __wHeaderTitle, value); }
        }

        private string __txtColumnName;
        public string txtColumnName {
            get { return __txtColumnName; }
            set { Set(() => txtColumnName, ref __txtColumnName, value); }
        }

        private List<Option> __OpLocationGrpLst = new List<Option>();
        public List<Option> OpLocationGrpLst {
            get {
                return __OpLocationGrpLst;
            }
            set { Set(() => OpLocationGrpLst, ref __OpLocationGrpLst, value); }
        }

        //Command Function
        //Just override the command which you use.
        public override void Run_ResetCommand() {
            _spvm.Reset();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            //Set_Transfer(new Share.Models.TransferModel(), true);
            _UcPagerVM.PageNum = 1;
            //LoadData();
            base.Run_SearchCommand();
        }
        public override void Run_AddCommand() {
            //ModelBase _param = new ModelBase() {
            //    bData = _spvm,
            //    bActionType = ActionType.INSERT,
            //    bFunctionCd = (base.FunctionCd == ViewModelCode.SHIFTUSERDTL) ? ViewModelCode.SHIFTUSERDTL : ViewModelCode.OPERATESHIFTUSERDTL,
            //};

            //CreatePageShiftUserDtl(_param);

            CreatePopup(typeof(ShiftUserDtlView).Module.Name, typeof(ShiftUserDtlView).FullName, "CCAsset_ShiftUserDtlView", new ModelBase() {
                bData = _spvm,
                bFunctionCd = (base.MenuFunctionCd == ViewModelCode.SHIFTUSERLST) ? ViewModelCode.SHIFTUSERDTL : ViewModelCode.OPERATESHIFTUSERDTL
            }, true, ActionType.INSERT);

            base.Run_AddCommand();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtnType == PopupResultType.Success)
                //LoadData();
                Run_Base_Command(CommandLst.SearchCommand);
        }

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

        #region Function
        private async void LoadData() {
            IsBusy = true;
            try {
                GetShiftUserLstRp _u = await _repository.GetShiftUserLst(new GetShiftUserLstRt() {
                    pLineGrp = LoginInfo.wLineGrp
                    ,
                    pDept = _spvm.UcList1VM.SelectedValue
                    ,
                    pCompNo = _spvm.UcCompanyVM.wCompNo
                    ,
                    pCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn
                    ,
                    pFmDate = _spvm.UcDateTimePeriodVM.wFmDateTime
                    ,
                    pToDate = _spvm.UcDateTimePeriodVM.wToDateTime,
                    pType = base.FunctionCd == ViewModelCode.SHIFTUSERLST ? "PLACE" : "OPERATE"
                    ,
                    pOperateLocationGrp = _spvm.UcList2VM.SelectedItem == null ? null : _spvm.UcList2VM.SelectedItem.KeyID,
                    bPageNum = _UcPagerVM.PageNum,
                    bPageSize = _UcPagerVM.PageSize
                });

                if (_u.wRecordCount > 0) {
                    if (FunctionCd == ViewModelCode.OPERATESHIFTUSERLST) {
                        //_u.wLst.ToList().ForEach(r => r.wDutyCompCName = r.wOpLocationGrpName);
                        _u.wLst.ToList().ForEach(r => r.wDutyCageCName = r.wOpLocationGrpName);
                    }
                    ShiftUserLstResult = new ObservableCollection<GetShiftUserLstResult>(_u.wLst);
                    _UcPagerVM.RecordCount = ShiftUserLstResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }
                } else {
                    if (ShiftUserLstResult != null)
                        ShiftUserLstResult.Clear();
                    _UcPagerVM.RecordCount = 0;
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } finally {
                IsBusy = false;
            }
        }

        private void InitSearchPanel(bool pIsOperate) {

            if (pIsOperate) {
                //不顯示公司，顯示場地組別

                LoadLocationGrpLst();
                _spvm.SearchPanelModel[0].pVisibility = false;
                _spvm.SearchPanelModel[1].pVisibility = true;
                //_spvm.SearchPanelModel[3].pVisibility = false;
                //                    _spvm.UcList2VM.ItemList
            } else {
                // _spvm.SearchPanelModel[4].pVisibility = false;
                _spvm.SearchPanelModel[0].pVisibility = true;
                _spvm.SearchPanelModel[1].pVisibility = false;
                // _spvm.SearchPanelModel[3].pVisibility = true;
            }
            _spvm.RefreshLayout();
        }

        private void EditData(object pRecord) {
            //ModelBase _param = new ModelBase() {
            //    bData = ((GetShiftUserLstResult)pRecord).RowID,
            //    bActionType = ActionType.UPDATE,
            //    bFunctionCd = (base.FunctionCd == ViewModelCode.SHIFTUSERDTL) ? ViewModelCode.SHIFTUSERDTL : ViewModelCode.OPERATESHIFTUSERDTL,
            //};

            //CreatePageShiftUserDtl(_param);

            //CreatePopup(typeof(ShiftUserDtlView), "", new ModelBase() {
            //    bRowID = ((GetShiftUserLstResult)pRecord).RowID,
            //    bData = _spvm,
            //}, true, ActionType.EDIT);

            CreatePopup(typeof(ShiftUserDtlView).Module.Name, typeof(ShiftUserDtlView).FullName, "CCAsset_ShiftUserDtlView", new ModelBase() {
                bRowID = ((GetShiftUserLstResult)pRecord).RowID,
                bData = _spvm,
                bFunctionCd = (base.MenuFunctionCd == ViewModelCode.SHIFTUSERLST) ? ViewModelCode.SHIFTUSERDTL : ViewModelCode.OPERATESHIFTUSERDTL
            }, true, ActionType.EDIT);

        }

        private async void LoadLocationGrpLst() {

            GetOperateLocationGrpLstRt _getOperateLoacationGrpLst = new GetOperateLocationGrpLstRt() {
                pActive = 'Y',
                pType = "OPERATELOCATION",
                bPageNum = 0
            };

            GetOperateLocationGrpLstRp rp = await _repository.GetOperateLocationGrpLst(_getOperateLoacationGrpLst);

            if (rp.msg != "OK") {
                ShowMessage(DialogType.Error, rp.msg);
                return;
            } else {
                if (rp.wRecordCount > 0) {
                    OpLocationGrpLst = (from o in rp.wLst
                                        select new Option() {
                                            KeyID = o.RowID,
                                            Key = o.RowID.ToString(),
                                            Title = o.wTitle,
                                            wDescr = o.wDescr
                                        }).ToList();
                    OpLocationGrpLst.Insert(0, new Option() { KeyID = null, Title = string.Empty });
                    _spvm.UcList2VM.ItemList = OpLocationGrpLst;
                    _spvm.RefreshLayout();

                } else {
                    if (OpLocationGrpLst != null) {
                        OpLocationGrpLst.Clear();
                    } else {
                        OpLocationGrpLst = new List<Option>();
                    }
                }
            }
        }


        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            //Messenger.Default.Send<FunctionMessage>(new FunctiseaonMessage() {
            //    pLibraryName = typeof(CompanyDtl).Module.Name,
            //    pNamespace = typeof(CompanyDtl).FullName,
            //    pMenuFunctionCd = "COMPANYDTL",
            //    pParentTypeKey = TypeKey,
            //    pParam = pParam
            //});
            // Popup View
            //CreatePopup(typeof(CompanyDtl), "COMPANYDTL_RTN", pParam,true);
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
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();
                    }
                    break;
            }
        }
        #endregion



        private void CreatePageShiftUserDtl(ModelBase pParam) {
            CreatePage(typeof(ShiftUserDtlView).Module.Name, typeof(ShiftUserDtlView).FullName, pParam.bFunctionCd, pParam, pParam.bActionType);
        }

    }
}