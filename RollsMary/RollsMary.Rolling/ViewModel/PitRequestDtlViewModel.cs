using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using GalaSoft.MvvmLight.Command;
using RollsMary.Rolling.RollingService;
using RollsMary.Rolling.Service;
using RollsMary.Rolling.View.Popup;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Rolling.ViewModel {
    public class PitRequestDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {



            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PitRequestDtlViewModel>(TypeKey);
        }

        private IRollingRepository _repository;
        private RollingRepository repository = new RollingRepository();

        #region Constructor
        public PitRequestDtlViewModel(IRollingRepository pRepository) {
            _repository = pRepository;
        }
        #endregion

        #region private properties
        private bool __confirmSave = false;
        #endregion private properties

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.PITREQUESTDTL;
            //@@ModuleTitle = Lang.txtRollTranMgmLst;

            this.TitleName = Lang.typePITREQUESTDTL_Core;
            base.Set_ViewModel();
        }



        private ObservableCollection<GetPitRequestListResult> _GetPitRequestLst = new ObservableCollection<GetPitRequestListResult>();
        public ObservableCollection<GetPitRequestListResult> GetPitRequestLst {
            get { return _GetPitRequestLst; }
            set {

                Set(() => GetPitRequestLst, ref _GetPitRequestLst, value);


            }
        }

        private ObservableCollection<GetPitRequestListResult> _editGetPitRequestLst = new ObservableCollection<GetPitRequestListResult>();
        public ObservableCollection<GetPitRequestListResult> EditGetPitRequestLst {
            get { return _editGetPitRequestLst; }
            set {
                Set(() => EditGetPitRequestLst, ref _editGetPitRequestLst, value);

            }
        }



        private string _actionType = "ADD";
        public string ParamActionType {
            get { return _actionType; }
            set {
                Set(() => ParamActionType, ref _actionType, value);
            }
        }

        public override void Preload() {

            if (ParamIn.bData is GetPitRequestListResult) {
                GetPitRequestLst.Add((GetPitRequestListResult)ParamIn.bData);
                EditGetPitRequestLst.Add((GetPitRequestListResult)ParamIn.bData);
            }

            base.Preload();
        }




        public override void Run_ResetCommand() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            base.Run_SearchCommand();
        }


        #region Function



        private async void LoadData() {
            try {


            } finally {
                IsBusy = false;
            }
        }

        #endregion


        public override bool Before_SaveCommand() {

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {

            SaveData();
        }


        private void SaveData() {




            try {
                List<GetPitRequestListResult> InsertList = EditGetPitRequestLst.ToList();

                if (GetPitRequestLst.FirstOrDefault().Equals(InsertList[0])) {
                    InsertList.Remove(InsertList[0]);
                }

                SetProcessEditPitReuestDtlRt pRt = new SetProcessEditPitReuestDtlRt();

                pRt.wLst = InsertList.ToArray();
                pRt.UpdBy = base.UpdateUserRid ?? 0;
                //  var _rp = await _repository.GetBlackListInfoByMatchKeyV2(new GetBlackListInfoByMatchKeyV2Rt { pCompNo = pCompNo, pCheckLst = pChecklist });
                SetProcessEditPitReuestDtlRp _rp = _repository.SetProcessEditPitReuestDtl(pRt);


                Run_CloseCommand(PopupResultType.Success);

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {

            }


        }

        private RelayCommand<object> __EditRequestCommand;
        public RelayCommand<object> EditRequestCommand {
            get {
                if (__EditRequestCommand == null) {
                    __EditRequestCommand = new RelayCommand<object>((param) => editRequest(param));
                }
                return __EditRequestCommand;
            }
        }

        private RelayCommand<object> __AddNewRequestCommand;
        public RelayCommand<object> AddNewRequestCommand {
            get {
                if (__AddNewRequestCommand == null) {
                    __AddNewRequestCommand = new RelayCommand<object>((param) => addRequest(param));
                }
                return __AddNewRequestCommand;
            }
        }


        public void editRequest(object pData) {

            string flowType = "";
            GetPitRequestListResult GetPitRequestListData = GetPitRequestLst.FirstOrDefault();

            long Rowid = 0;
            if (pData is GetPitRequestListResult) {
                GetPitRequestListData = pData as GetPitRequestListResult;
                //  GetPitRequestListResult currObject = EditGetPitRequestLst.Where(a => a.RowID == RtnObject.RowID).FirstOrDefault();
                //          int index = EditGetPitRequestLst.IndexOf(currObject);
                Rowid = EditGetPitRequestLst.IndexOf(pData as GetPitRequestListResult);

            }

            if (((GetPitRequestListResult)ParamIn.bData).TranType == "CHECKIN" || ((GetPitRequestListResult)ParamIn.bData).TranType == "ADDCAPITAL") {

                flowType = "CHECKIN";
            } else {
                flowType = "CAGE";

            }

            ModelBase _param = new ModelBase() { bData = GetPitRequestListData, bActionType = ActionType.EDIT, bFunctionCd = ViewModelCode.PITREQUESTEDIT, bFlowCd = flowType, bRowID = Rowid };

            CreatePopup(typeof(PopupRollingRequestEditView), "PopupRollingRequestEditView", _param, true);
        }

        public void addRequest(object pData) {

            string flowType = "";
            GetPitRequestListResult GetPitRequestListData = new GetPitRequestListResult();
            if (pData is GetPitRequestListResult) {
                GetPitRequestListData = pData as GetPitRequestListResult;
            }

            if (((GetPitRequestListResult)ParamIn.bData).TranType == "CHECKIN" || ((GetPitRequestListResult)ParamIn.bData).TranType == "ADDCAPITAL") {

                flowType = "CHECKIN";
            } else {
                flowType = "CAGE";

            }

            ModelBase _param = new ModelBase() { bData = GetPitRequestListData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.PITREQUESTEDIT, bFlowCd = flowType, bRowID = 0 };

            CreatePopup(typeof(PopupRollingRequestEditView), "PopupRollingRequestEditView", _param, true);
        }



        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {


            if (pFunctionCd == ViewModelCode.PITREQUESTEDIT && pRtnType == PopupResultType.Success) {
                if (pRtn != null) {
                    /*
                    EditGetPitRequestLst.Clear();
                    foreach (var item in (ObservableCollection<GetPitRequestListResult>)GetPitRequestLst) {
                        EditGetPitRequestLst.Add(item);
                    }*/
                    GetPitRequestListResult RtnObject = (GetPitRequestListResult)pRtn.bData;


                    if (pRtn.bActionType == ActionType.EDIT) {

                        EditGetPitRequestLst[(int)pRtn.bRowID] = RtnObject;

                    } else {

                        if (pRtn.bData is GetPitRequestListResult) {
                            GetPitRequestListResult GetPitRequestListData = GetPitRequestLst.FirstOrDefault();

                            GetPitRequestListResult newPitRequestDtl = (GetPitRequestListResult)pRtn.bData;
                            newPitRequestDtl.RowID = GetPitRequestListData.RowID;
                            newPitRequestDtl.RollTranNo = "";
                            newPitRequestDtl.ReferNo = "";
                            newPitRequestDtl.SettleUUID = "";
                            EditGetPitRequestLst.Add(newPitRequestDtl);
                        }
                    }
                }
            }
        }

        /*
        if (pFunctionCd == ViewModelCode.POPUPADDNEWBANKACCOUNT) {

            if (pRtn != null) {
                List<Option> tmp_AgentBankAccountOptLst = new List<Option>();
                if (_AgentBankAccountOptLst.Count > 0) {
                    tmp_AgentBankAccountOptLst = _AgentBankAccountOptLst;
                }

                if (pRtn.bData != null) {
                    BankInfoDataModel paramOut = ((BankInfoDataModel)pRtn.bData);
                    Option BankOpt = new Option {
                        Key = paramOut.BankAccNum,
                        Title = "(" + paramOut.BankCode + ")" + paramOut.BankAccNum
                    };

                    tmp_AgentBankAccountOptLst.Add(BankOpt);
                    AgentBankAccountOptLst = tmp_AgentBankAccountOptLst;
                    newBankList.Add(paramOut);
                    _selectedBankNum = paramOut.BankAccNum;

                    SelectedAgentBankAccountItem = paramOut.BankAccNum;

                    IsAddedNewBank = true;
                }




            }
        }


        if (pFunctionCd == ViewModelCode.POPUPADDNEWBANKREMREQCONFIRM && pRtnType == PopupResultType.Success) {
            SaveData();
            base.Run_SaveCommand();
        }
        */


    }
}
