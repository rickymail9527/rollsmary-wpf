using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Poker.PokerService;
using RollsMary.Poker.Service;
using RollsMary.Poker.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Input;
namespace RollsMary.Poker.ViewModel {
    /// <summary>
    /// 戶口資料 > 戶口列表
    /// </summary>
    public class PokerLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {

                _UcPagerVM.Cleanup();
            }

            if (UcUnderPagerVM != null) {

                UcUnderPagerVM.Cleanup();
            }
            _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PokerLstViewModel>(TypeKey);

        }

        private IPokerRepository _repository;

        public PokerLstViewModel(IPokerRepository pRepository) { _repository = pRepository; }

        public override void Set_ViewModel() {


            FunctionCd = ViewModelCode.POKERLST;
            SetDtlTitleName(Lang.typePOKERLST_Core);
            ModuleTitle = Lang.typePOKERLST_Core;
            this.TitleName = Lang.typePOKERLST_Core;
            base.Set_ViewModel();
        }
        public override void Preload() {

            LoadTableLst();

            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }


        #region private

        private void getPageList() {

            EReturnPokerTranLst = new DataList<GetPokerTranLstResult>(PokerTranLst_Org.Skip((UcPagerVM.PageNum - 1) * UcPagerVM.PageSize).Take(UcPagerVM.PageSize));
            PokerPlayerList = new DataList<GetPokerTranAgentLstbyFilterResult>();

        }



        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            /*  if (pFunctionCd == ViewModelCode.POKERDTL) {
                  SearchStr_Org = _spvm.GetSearchStr();
                  Run_SearchCommand();
              }
              */


            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        //  private List<Option> RoomLst = new List<Option>();
        private List<Option> TableLst = new List<Option>();

        private DataList<GetPokerTranLstResult> _PokerTranLst_Org = new DataList<GetPokerTranLstResult>();
        public DataList<GetPokerTranLstResult> PokerTranLst_Org {
            get { return _PokerTranLst_Org; }
            set {
                Set(() => PokerTranLst_Org, ref _PokerTranLst_Org, value);
            }
        }


        private DataList<GetPokerTranLstResult> _EReturnPokerTranLst = new DataList<GetPokerTranLstResult>();
        public DataList<GetPokerTranLstResult> EReturnPokerTranLst {
            get { return _EReturnPokerTranLst; }
            set {
                Set(() => EReturnPokerTranLst, ref _EReturnPokerTranLst, value);
            }
        }


        private DataList<GetPokerTranLstResult> _PokerTranLst = new DataList<GetPokerTranLstResult>();
        public DataList<GetPokerTranLstResult> PokerTranLst {
            get { return _PokerTranLst; }
            set {
                Set(() => PokerTranLst, ref _PokerTranLst, value);
            }
        }

        private GetPokerTranLstResult __PokerTranData = new GetPokerTranLstResult();
        public GetPokerTranLstResult PokerTranData {
            get { return __PokerTranData; }
            set {
                Set(() => PokerTranData, ref __PokerTranData, value);
                if (PokerTranData != null) {
                    GetPlayerList(PokerTranData.PokerTranRID);
                }
            }
        }

        private DataList<GetPokerTranAgentLstbyFilterResult> _allPokerTranPlayerList = new DataList<GetPokerTranAgentLstbyFilterResult>();
        public DataList<GetPokerTranAgentLstbyFilterResult> allPokerTranPlayerList {
            get { return _allPokerTranPlayerList; }
            set {
                Set(() => allPokerTranPlayerList, ref _allPokerTranPlayerList, value);
            }
        }




        private DataList<GetPokerTranAgentLstbyFilterResult> _PokerPlayerList = new DataList<GetPokerTranAgentLstbyFilterResult>();
        public DataList<GetPokerTranAgentLstbyFilterResult> PokerPlayerList {
            get { return _PokerPlayerList; }
            set {
                Set(() => PokerPlayerList, ref _PokerPlayerList, value);
            }
        }




        private async void GetPlayerList(long PokerTranRID) {
            try {




                if (allPokerTranPlayerList.Count > 0) {
                    PokerPlayerList = new DataList<GetPokerTranAgentLstbyFilterResult>(allPokerTranPlayerList.Where(w => w.PokerTranRID == PokerTranRID));
                } else {
                    //_UcPagerVM.RecordCount = 0;
                    PokerPlayerList = new DataList<GetPokerTranAgentLstbyFilterResult>();
                }

            } catch (System.Exception) {
                //throw;
            } finally {
                //  IsBusy = false;
            }
        }


        #endregion


        #region uc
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

                    //用戶狀態
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList1,
                        pSeq = 2,
                        pVisibility = false,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pUcList_ItemList = Share.Global.OptionLst.Poker.AgentStageOptLst.Options_all,
                        pUcList_ItemListName = Lang.txtAccountStatus1
                    });


                    // 公司
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Company,
                        pSeq = 3,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,

                        pCompIsShowLocation = true,
                        pCompIsShowCurrCode = false
                    });

                    //日期
                    _spvm.SearchPanelModel.Add(new SearchPanelModel() {
                        pControl = SearchControl.DateTimePeriod,
                        pDatePeriod_txtDatePeriod = Lang.wDateTime,
                        pVisibility = true,
                        pSeq = 4,
                        pParentPanel = ParentPanel.NormalPanel
                    });


                    //貨幣
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList2,
                        pSeq = 5,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pUcList_ItemList = Share.Global.OptionLst.Poker.PokerCurrCodeOptLst.Options_All,
                        pUcList_ItemListName = Lang.txtCurrency
                    });



                    //賭局狀態
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList3,
                        pSeq = 6,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pUcList_ItemList = Share.Global.OptionLst.Poker.PokerGameStageOptLst.Options_all,

                        pUcList_ItemListName = Lang.wPokerGameStage
                    });
                    _spvm.UcList3VM.SelectedValue = "OPEN";

                    //Table Name
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList4,
                        pSeq = 8,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        //   pUcList_ItemList = Share.Global.OptionLst.Poker.PokerGameStageOptLst.Options_all,
                        pUcList_ItemListName = Lang.wTableCName
                    });


                    if (_spvm != null) {


                        //__spvm.UcList9VM.PropertyChanged += UcList9VM_PropertyChanged;
                        //__spvm.UcList9VM.PropertyChanged += UcList9VM_PropertyChanged;

                        _spvm.UcCompanyVM.PropertyChanged += UcCompany_PropertyChanged;


                    }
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

        private UcPagerViewModel _UcUnderPagerVM;

        public UcPagerViewModel UcUnderPagerVM {
            get {
                if (_UcUnderPagerVM == null) {
                    _UcUnderPagerVM = new UcPagerViewModel();

                }
                return _UcUnderPagerVM;
            }
        }







        void UcCompany_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "SelectedCompany":
                    LoadTableLst();
                    break;

            }
        }

        #endregion


        #region Command

        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return _editGrid;
            }
        }

        private void EditData(object pRecord) {
            GetPokerTranLstResult GetPokerTranLstData = pRecord as GetPokerTranLstResult;
            ModelBase _param = new ModelBase() { bData = GetPokerTranLstData, bActionType = ActionType.EDIT, bFunctionCd = ViewModelCode.POKERDTL, bRowID = GetPokerTranLstData.PokerTranRID };

            CreatePage(typeof(PokerDtlView).Module.Name, typeof(PokerDtlView).FullName, _param.bFunctionCd, _param, _param.bActionType);
        }



        public override void Run_AddCommand() {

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

            _UcPagerVM.PageSize = 20;
            LoadData(true);

            base.Run_SearchCommand();
        }

        private async void LoadData(bool search = false) {
            IsBusy = true;
            try {
                int pageSize = _UcPagerVM.PageSize;
                int pageNum = _UcPagerVM.PageNum - 1;


                GetPokerTranLstRt rt = new GetPokerTranLstRt() { };
                GetPokerTranAgentLstbyFilterRt AgentLstRt = new GetPokerTranAgentLstbyFilterRt() { };

                if (search) {

                    rt.pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;
                    rt.pTranAgentRecStatus = _spvm.UcList1VM.SelectedValue;
                    rt.pCompNo = _spvm.UcCompanyVM.SelectedCompany.wCompNo;
                    rt.pFromDate = _spvm.UcDateTimePeriodVM.wFmDateTime;
                    rt.pToDate = _spvm.UcDateTimePeriodVM.wToDateTime;
                    rt.pCurrCode = _spvm.UcList2VM.SelectedValue;
                    rt.pRecStage = _spvm.UcList3VM.SelectedValue;
                    rt.pTableCodeIn = _spvm.UcList4VM.SelectedValue;

                    AgentLstRt.pAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;
                    AgentLstRt.pTranAgentRecStatus = _spvm.UcList1VM.SelectedValue;
                    AgentLstRt.pCompNo = _spvm.UcCompanyVM.SelectedCompany.wCompNo;
                    AgentLstRt.pFromDate = _spvm.UcDateTimePeriodVM.wFmDateTime;
                    AgentLstRt.pToDate = _spvm.UcDateTimePeriodVM.wToDateTime;
                    AgentLstRt.pCurrCode = _spvm.UcList2VM.SelectedValue;
                    AgentLstRt.pRecStage = _spvm.UcList3VM.SelectedValue;
                    AgentLstRt.pTableCodeIn = _spvm.UcList4VM.SelectedValue;
                }



                if (SearchPanelVM != null)
                    SearchPanelVM.ShowShortSearchPanel();


                var _Task_GetPokerTranLst = Task.Run(() => _repository.GetPokerTranLstAsync(rt));
                var _Task_GetPokerTranAgentLst = Task.Run(() => _repository.GetPokerTranAgentLstbyFilterAsync(AgentLstRt));
                await Task.WhenAll(_Task_GetPokerTranLst, _Task_GetPokerTranAgentLst);



                //      GetPokerTranLstRp _u = await _repository.GetPokerTranLst(rt);

                if (_Task_GetPokerTranLst.Result.wRecordCount > 0) {

                    PokerTranLst_Org = new DataList<GetPokerTranLstResult>(_Task_GetPokerTranLst.Result.wLst);
                    PokerTranLst = new DataList<GetPokerTranLstResult>(_Task_GetPokerTranLst.Result.wLst);
                    EReturnPokerTranLst = new DataList<GetPokerTranLstResult>(_Task_GetPokerTranLst.Result.wLst.Skip(pageNum * pageSize).Take(pageSize));
                    PokerPlayerList = new DataList<GetPokerTranAgentLstbyFilterResult>();
                    _UcPagerVM.RecordCount = _Task_GetPokerTranLst.Result.wLst.Count();
                } else {

                    PokerTranLst_Org = new DataList<GetPokerTranLstResult>();
                    PokerTranLst = new DataList<GetPokerTranLstResult>();
                    EReturnPokerTranLst = new DataList<GetPokerTranLstResult>();
                    PokerPlayerList = new DataList<GetPokerTranAgentLstbyFilterResult>();
                    _UcPagerVM.RecordCount = 0;
                }


                if (_Task_GetPokerTranAgentLst.Result.wRecordCount > 0) {
                    allPokerTranPlayerList = new DataList<GetPokerTranAgentLstbyFilterResult>(_Task_GetPokerTranAgentLst.Result.wLst);

                } else {
                    allPokerTranPlayerList = new DataList<GetPokerTranAgentLstbyFilterResult>();
                }


                UcPagerVM.PageNum = 1;
                Set_CommandEnable(CommandLst.SaveCommand, true, false);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + ex.Message);

            } finally {
                IsBusy = false;
            }

        }

        private async void LoadTableLst() {
            List<Option> _opLst = new List<Option>();
            try {
                GetTableRt _rt = new GetTableRt() {
                    pCompNo = _spvm.UcCompanyVM.SelectedCompany.wCompNo,
                    pCageCodeIn = _spvm.UcCompanyVM.SelectedCompany.wCageCodeIn,
                    pPageSize = 9999,
                    bPageNum = 1
                };

                GetTableRp _rp = await _repository.GetTableAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        _opLst = (from o in _rp.wLst
                                  select new Option {
                                      Key = o.wTableCodeIn.ToString(),
                                      //       Title = "(" + o.wCageCName + " Room " + o.wRoomCName + ") " + o.wTableCName
                                      Title = "(Room " + o.wRoomCName + ") " + o.wTableCName
                                  }).ToList();
                        _opLst.Insert(0, new Option() { Key = null, Title = Lang.All });
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _rp.msg);
                }


                //  RoomLst = _opLst;
                _spvm.UcList4VM.ItemList = _opLst;
                //    return _opLst;
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
                //  return _opLst;
            }
        }




        #endregion

        #region Data Binding
        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {

                    } else {
                        getPageList();
                    }
                    break;
            }
        }

        void _UcUnderPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {

                    }
                    break;
            }
        }




        #endregion


    }

}
