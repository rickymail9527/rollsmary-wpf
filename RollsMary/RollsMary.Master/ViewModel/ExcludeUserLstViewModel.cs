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
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace RollsMary.Master.ViewModel {
    public class ExcludeUserLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            _spvm.Cleanup();
            UcStaffVM.Cleanup();

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ExcludeUserLstViewModel>(TypeKey);
        }

        private IMasterRepository __repository;

        public ExcludeUserLstViewModel(IMasterRepository pRepository) { __repository = pRepository; }

        public override void Set_ViewModel() {

            FunctionCd = ViewModelCode.EXCLUDEUSER;
            ModuleTitle = Lang.typeEXCLUDEUSER_Core;
            TitleName = Lang.typeEXCLUDEUSER_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {

            Set_CommandEnable(CommandLst.SaveCommand, true);
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Run_Base_Command(CommandLst.SearchCommand);

            Run_SearchCommand();
            base.Preload();
        }

        private DataList<GetExcludeUserResult> _ExcludeUserData = new DataList<GetExcludeUserResult>();
        public DataList<GetExcludeUserResult> ExcludeUserData { get { return _ExcludeUserData; } set { Set(() => ExcludeUserData, ref _ExcludeUserData, value); } }
        private List<long> DelExcludeUser = new List<long>();

        #region UC

        //Search Panel Binding
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UsrId, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });

                    //Add what you want in Search panel
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCodeIn, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Location, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.AdvPanel });
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.DateTimePeriod, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Company, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });

                }
                return _spvm;
            }
        }

        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PageSize = 999;
                    _UcPagerVM.PageNum = 1;
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        #endregion

        #region Getter & Setter
        private UcUserViewModel _UcStaffVM;
        public UcUserViewModel UcStaffVM {
            get {
                if (_UcStaffVM == null) {
                    _UcStaffVM = new UcUserViewModel();
                    // _UcStaffVM.PropertyChanged += _UcStaffVM_PropertyChanged;
                    //_UcStaffVM.wDeptFilter = "HOUSEKEEPER";
                    _UcStaffVM.VisNameLabel = Visibility.Collapsed;
                    //_UcStaffVM.UsrDataLst = _UcStaffVM.UsrDataLst.Where(a => a.wDept == "HOUSEKEEPER").ToList();
                    //_UcStaffVM.UsrDataFullLst = _UcStaffVM.UsrDataFullLst.Where(a => a.wDept == "HOUSEKEEPER").ToList();
                }
                return _UcStaffVM;
            }
            set {
                Set(() => UcStaffVM, ref _UcStaffVM, value);
            }
        }
        #endregion


        #region Function

        private async void LoadData() {
            IsBusy = true;
            try {
                GetExcludeUserRt _rt = new GetExcludeUserRt() { pExcludeUserRID = _UcStaffVM.wUsrRid ?? 0, pUsrId = "", bPageNum = _UcPagerVM.PageNum, bPageSize = _UcPagerVM.PageSize };
                GetExcludeUserRp _u = await __repository.GetExcludeUserAsync(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetExcludeUserResult[] _lst = _u.wLst;

                        ExcludeUserData = new DataList<GetExcludeUserResult>(_lst);
                        _UcPagerVM.RecordCount = ExcludeUserData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        //if (_spvm != null) {
                        //    _spvm.ShowShortSearchPanel();
                        //}
                    } else {
                        ExcludeUserData = new DataList<GetExcludeUserResult>();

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


        #region Command Function
        public override bool Before_SaveCommand() {

            if (ExcludeUserData.GetChange().Count == 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgNoChange);
                return false;
            }

            foreach (var item in ExcludeUserData.GetChange()) {
                if (string.IsNullOrEmpty(item.wUsrId)) {
                    ShowMessage(DialogType.Caution, string.Concat(Lang.txtMsgInfoPlsInput, Lang.txtLoginUsrId));
                    return false;
                }
            }

            return base.Before_SaveCommand();
        }


        public override void Run_SaveCommand() {

            Save_Data();

            base.Run_SaveCommand();
        }

        private void Save_Data() {
            IsBusy = true;
            try {
                DataList<GetExcludeUserResult> UpdateData = ExcludeUserData.GetChange();
                //DataList<GetExcludeUserResult> UpdateData = new DataList<GetExcludeUserResult>();
                //foreach (GetExcludeUserResult model in ExcludeUserData) {
                //    if (model.RowID == null || model.RowID == 0) {
                //        UpdateData.Add(new GetExcludeUserResult() { RowID = 0, CrtBy = UpdateUserRid ?? 0, CrtTimestamp = DateTime.UtcNow.AddHours(8), EffectiveDate = DateTime.UtcNow.AddHours(8), ExpiryDate = model.ExpiryDate, RecStatus = model.RecStatus, RecType = model.RecType, UpdBy = model.UpdBy, UpdDT = model.UpdDT, UserRID = model.UserRID, RecordState = "I" });
                //    } else {
                //        UpdateData.Add(new GetExcludeUserResult() { RowID = model.RowID, CrtBy = model.CrtBy, CrtTimestamp = model.CrtTimestamp, EffectiveDate = model.EffectiveDate, ExpiryDate = model.ExpiryDate, RecStatus = model.RecStatus, RecType = model.RecType, UpdBy = model.UpdBy, UpdDT = model.UpdDT, UserRID = model.UserRID, RecordState = "U" });
                //    }
                //}
                //foreach (long rid in DelExcludeUser) {
                //    UpdateData.Add(new GetExcludeUserResult() { RowID = rid, RecordState = "D" });
                //}

                foreach (var item in UpdateData) {
                    item.UpdBy = UpdateUserRid ?? 0;
                }
                string _u = __repository.SetExcludeUser(new SetExcludeUserRt() { bMainCompNo = LoginInfo.wCompMainNo, pData = UpdateData.ToArray() });

                if (_u == "OK") {
                    LoadData();
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + _u);
                }

            } catch (Exception ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);

            } finally {
                IsBusy = false;
            }
        }


        //private ICommand __Call_AddNewUser;
        //public ICommand Call_AddNewUser {
        //    get {
        //        if (__Call_AddNewUser == null) {
        //            __Call_AddNewUser = new RelayCommand<object>((param) => AddNewUser());
        //        }
        //        return __Call_AddNewUser;

        //    }
        //}



        //Grid Command
        private ICommand _DelCommand;
        public ICommand DelCommand {
            get {
                if (_DelCommand == null) {
                    _DelCommand = new RelayCommand<GetExcludeUserResult>((param) => Del_Data(param));
                }
                return _DelCommand;
            }
        }

        private void Del_Data(GetExcludeUserResult pItem) {
            ExcludeUserData.Remove(pItem);
            if (pItem.RowID != null)
                DelExcludeUser.Add(pItem.RowID);
        }



        //public override bool Before_SearchCommand() {
        //    SearchStr = _spvm.GetSearchStr();

        //    return base.Before_SearchCommand();
        //}

        //private ICommand _SearchCommand;
        //public ICommand SearchCommand {
        //    get {
        //        if (_SearchCommand == null) {
        //            _SearchCommand = new RelayCommand<GetExcludeUserResult>((param) => Run_SearchCommand());
        //        }
        //        return _SearchCommand;
        //    }
        //}


        public override void Run_AddCommand() {

            //new BankInfoDataModel() { };
            CreatePopup(typeof(ExcludeUserPopupView), ViewModelCode.EXCLUDEUSERPOPUP, null, false, RollsMary.Share.Global.Constants.ActionType.INSERT, true);

            base.Run_AddCommand();
        }


        public override void Run_ResetCommand() {
            Run_Base_Command(CommandLst.SearchCommand);

            base.Run_ResetCommand();
        }



        public override void Run_SearchCommand() {
            if (ExcludeUserData.GetChange().Count > 0) {
                var _confrim = ShowDialogMessage(Lang.msgInfoRecUpdated_ConfirmSearch, DialogType.Confirm);
                if (_confrim) {
                    LoadData();
                }
            } else {
                LoadData();
            }

            base.Run_SearchCommand();
        }


        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            //CreatePage(typeof(CompanyDtlView).Module.Name, typeof(CompanyDtlView).FullName, ViewModelCode.COMPANYDTL, pParam, pParam.bActionType);

            // Popup View
            //CreatePopup(typeof(CompanyDtlView), "COMPANYDTL_RTN", pParam,true);
        }

        #endregion Command Function


        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtn == null) {
                pRtn = new ModelBase();
            }


            if (pFunctionCd == ViewModelCode.EXCLUDEUSERPOPUP) {

                if (pRtn != null) {
                    if (pRtn.bData != null) {
                        GetExcludeUserResult _tmpExcludeUser = pRtn.bData as GetExcludeUserResult;
                        ExcludeUserData.Add(_tmpExcludeUser);
                    }

                    //List<Option> tmp_AgentBankAccountOptLst = new List<Option>();
                    //if (_AgentBankAccountOptLst.Count > 0) {
                    //    tmp_AgentBankAccountOptLst = _AgentBankAccountOptLst;
                    //}

                    //if (pRtn.bData != null) {
                    //    GetExcludeUserResult paramOut = ((GetExcludeUserResult)pRtn.bData);
                    //    Option BankOpt = new Option {
                    //        Key = paramOut.BankAccNum,
                    //        Title = "(" + paramOut.BankCode + ")" + paramOut.BankAccNum
                    //    };

                    //    tmp_AgentBankAccountOptLst.Add(BankOpt);
                    //    AgentBankAccountOptLst = tmp_AgentBankAccountOptLst;
                    //    newBankList.Add(paramOut);
                    //    _selectedBankNum = paramOut.BankAccNum;

                    //    SelectedAgentBankAccountItem = paramOut.BankAccNum;

                    //    IsAddedNewBank = true;
                    //}

                    //  ((GetExcludeUserResult)pRtn.bData).
                    /*
                    if (pRtn.bMsg != null && pRtn.bType == "CAPITAL") {
                        CapitalRemark = pRtn.bMsg;
                    }
                    if (pRtn.bData != null && pRtn.bType == "CAPITAL") {
                        List<GetPokerTranAgentCapitalLstResult> _tmpCapitalRemarkChangeList = pRtn.bData as List<GetPokerTranAgentCapitalLstResult>;
                       
                        __capitalRemarkChangeList = new DataList<GetPokerTranAgentCapitalLstResult>(_tmpCapitalRemarkChangeList);
 
                    }
 
                    if (pRtn.bMsg != null && pRtn.bType == "LEAVE") {
                        LeaveRemark = pRtn.bMsg;
                    }
                    if (pRtn.bData != null && pRtn.bType == "LEAVE") {
                        List<GetPokerTranAgentCapitalLstResult> _tmpLeaveRemarkChangeList = pRtn.bData as List<GetPokerTranAgentCapitalLstResult>;
                     
                        __leaveRemarkChangeList = new DataList<GetPokerTranAgentCapitalLstResult>(_tmpLeaveRemarkChangeList);
                      
                    }*/


                }
            }

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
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