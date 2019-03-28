using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.TeleBet.Model.Message;
using RollsMary.TeleBet.Service;
using RollsMary.TeleBet.TelebetService;
using RollsMary.TeleBet.View;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Windows.Input;

namespace RollsMary.TeleBet.ViewModel {
    public class PropsChipTranLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PropsChipTranLstViewModel>(TypeKey);
        }

        #region private properties
        private ITelebetRepository _repository;

        #endregion private properties

        #region Constructor
        public PropsChipTranLstViewModel(ITelebetRepository pRepository) {
            _repository = pRepository;
        }
        #endregion

        private SearchPanelViewModel _spvm;

        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    //上線， 中文姓名，登入戶口，狀態
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pSeq = 1, pVisibility = true, pCompIsShowAllCompany = true, pParentPanel = ParentPanel.NormalPanel });
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.DateShift, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    var chipLst = Share.Global.OptionLst.CounterBalChipCodeTypeOptLst.Options;
                    //這裏Filter沒所謂， 所以去掉過濾  2019-02-23 ,OP#25666 晨麗1 和 晨麗2 只顯示 E城碼
                    //if (Share.Global.LoginInfo.wCompNo == 33 || Share.Global.LoginInfo.wCompNo == 34) {
                    //    chipLst = chipLst.Where(w => w.Key == "EC").ToList();
                    //}
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList1,
                        pSeq = 3,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ItemList = chipLst,
                        pUcList_ItemListName = Lang.wChipCode
                    });

                    if ((Share.Global.LoginInfo.wCompNo == 33 || Share.Global.LoginInfo.wCompNo == 34) && Share.Global.SysInfo.GetLoginInfoSysParam("IS_ENABLE_SCMV3", "") == "Y") {
                        _spvm.UcList1VM.SelectedValue = "EC";
                    }
                    SetInitSearchPanel();
                }
                return _spvm;
            }
        }

        private void SetInitSearchPanel() {
            //_spvm.UcList1VM.SelectedItem.Key = "";
            _spvm.UcDateShiftVM.wDate = DateTime.UtcNow.AddHours(8).Date;
        }

        // private string __titleName = "";
        //public string TitleName { get { return __titleName; } set { Set(() => TitleName, ref __titleName, value); } }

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

        private ObservableCollection<GetPropsChipTranResult> _PropsChipTranResult;
        public ObservableCollection<GetPropsChipTranResult> PropsChipTranResult {
            get { return _PropsChipTranResult; }
            set { Set(() => PropsChipTranResult, ref _PropsChipTranResult, value); }
        }

        private GetPropsChipTranResult SelectedPropsChipTranResult;

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.PROPSCHIPTRANLST;
            ModuleTitle = Lang.typePROPSCHIPTRANLST_Core;
            this.TitleName = Lang.typePROPSCHIPTRANLST_Core;

            base.Set_ViewModel();

        }

        #region Command
        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<GetPropsChipTranResult>(OnEditCommand);

                }
                return _editGrid;
            }
        }
        #endregion


        public override void Preload() {
            if (ParamIn != null && ParamIn.bRt != null) {



                FunctionCd = ViewModelCode.PROPSCHIPTRANLST;
                TitleName = Lang.typePROPSCHIPTRANLST_Core;
                this.TitleName = Lang.typePROPSCHIPTRANLST_Core;




                //Run_Base_Command(CommandLst.SearchCommand);

            }
            //LoadData();
            base.Preload();
        }

        //public override void Run_AddCommand() {
        //    ModelBase _param = new EditRemittanceTranMessage() { RowId = -1, bActionType = ActionType.INSERT, pActionType = 'I', bFunctionCd = FunctionCd };
        //    CreatePagePropsChipTranDtl(_param);
        //    base.Run_AddCommand();
        //}

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();
            //__PageAgentCodeIn = _spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            //LoadData();
            SearchStr_Org = _spvm.GetSearchStr();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
                SetInitSearchPanel();
            }
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }



        #region private function
        private async void LoadData() {
            try {

                GetPropsChipTranRt pRt = new GetPropsChipTranRt();
                pRt.pCompno = _spvm.UcCompanyVM.wCompNo;
                pRt.pCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn;
                pRt.pDate = _spvm.UcDateShiftVM.wDate ?? DateTime.Now;
                pRt.pShift = Convert.ToChar(_spvm.UcDateShiftVM.wShift);
                pRt.pCurrCode = _spvm.UcCompanyVM.wCurrCode;
                pRt.pChipCode = _spvm.UcList1VM.Key;

                GetPropsChipTranRp _rp = new GetPropsChipTranRp();
                _rp = await _repository.GetPropsChipTran(pRt);
                if (_rp.wRecordCount > 0 && _rp.msg == "OK") {
                    PropsChipTranResult = new ObservableCollection<GetPropsChipTranResult>(_rp.wLst);
                    _UcPagerVM.RecordCount = PropsChipTranResult.Count;
                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }
                } else {
                    _UcPagerVM.RecordCount = 0;
                    if (PropsChipTranResult != null) {
                        PropsChipTranResult.Clear();
                    }
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }

            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
            }


        }
        #endregion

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

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            CreatePagePropsChipTranDtl(pParam);
        }


        private void CreatePagePropsChipTranDtl(ModelBase pParam) {
            CreateFlowPopup(typeof(PropsChipTranDtlView).Module.Name, typeof(PropsChipTranDtlView).FullName, ViewModelCode.PROPSCHIPTRANDTL, new FlowModel() { bFlowCd = "PropsChip", pPropsChipRowID = ((GetPropsChipTranResult)pParam.bData).RowID, bActionType = ActionType.EDIT }, pParam, ActionType.EDIT);
            //CreatePage(typeof(PropsChipTranDtlView).Module.Name, typeof(PropsChipTranDtlView).FullName, ViewModelCode.PROPSCHIPTRANDTL, pParam, pParam.bActionType);

        }

        private void OnEditCommand(GetPropsChipTranResult pData) {
            Check_ActionCodeProcess("EDIT", new EditRemittanceTranMessage() { RowId = pData.RowID, bActionType = ActionType.EDIT, pActionType = 'U', bFunctionCd = "PROPSCHIPTRANLST", bData = pData });
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.AGENTFOLLOWDTL };

            //CreatePage(typeof(PropsChipTranDtlView).Module.Name, typeof(PropsChipTranDtlView).FullName, ViewModelCode.PROPSCHIPTRANDTL, new EditRemittanceTranMessage() { bActionType = ActionType.INSERT, pActionType = 'I', bFunctionCd = "PROPSCHIPTRANLST" }, ActionType.INSERT);
            CreateFlowPopup(typeof(PropsChipTranDtlView).Module.Name, typeof(PropsChipTranDtlView).FullName, ViewModelCode.PROPSCHIPTRANDTL, new FlowModel() { bFlowCd = "PropsChip", pPropsChipRowID = 0, bActionType = ActionType.INSERT }, new Model.TelebetModel() { }, ActionType.INSERT);
            base.Run_AddCommand();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            Run_SearchCommand();
        }


    }
}
