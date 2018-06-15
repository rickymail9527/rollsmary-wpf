using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Settlement.ViewModel {
    public class SettleInstantCardSetLstViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SettleInstantCardSetLstViewModel>(TypeKey);
        }

        #region private properties
        private BaseRepository __brepository = new BaseRepository();

        private ISettlementRepository __repository;

        private string __tmpAgentCode = "";

        private string __tmpLvlAgentCode = "";

        private DataList<GetSettleInstantCardSetLstResult> __tmpCardLst = new DataList<GetSettleInstantCardSetLstResult>();
        #endregion

        public SettleInstantCardSetLstViewModel(ISettlementRepository repository) {
            __repository = repository;
        }

        #region getter and setter
        //Search Panel
        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.UcList1,
                        pSeq = 1,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pUcList_ShowType = UcListShowType.ComboBox,
                        pUcList_ItemList = Share.Global.OptionLst.SettleInstantCardTypeOptLst.FilterOptions,
                        pUcList_ItemListName = Lang.global_txtType

                    });
                    _spvm.UcList1VM.SelectedValue = "";
                }
                return _spvm;
            }
        }

        private DataList<GetSettleInstantCardSetLstResult> __settleInstantCardSetLst = new DataList<GetSettleInstantCardSetLstResult>();
        public DataList<GetSettleInstantCardSetLstResult> SettleInstantCardSetLst { get { return __settleInstantCardSetLst; } set { Set(() => SettleInstantCardSetLst, ref __settleInstantCardSetLst, value); } }

        private GetSettleInstantCardSetLstResult __selectedSettleInstantCard = null;
        public GetSettleInstantCardSetLstResult SelectedSettleInstantCard {
            get { return __selectedSettleInstantCard; }
            set { Set(() => SelectedSettleInstantCard, ref __selectedSettleInstantCard, value); }
        }

        //Command
        private ICommand _getAgentCommand;
        public ICommand GetAgentCommand {
            get {
                if (_getAgentCommand == null) {
                    _getAgentCommand = new RelayCommand<object>((param) => OnGetAgentCommand((param as string)));
                }
                return _getAgentCommand;
            }
        }

        private ICommand _getLvlAgentCommand;
        public ICommand GetLvlAgentCommand {
            get {
                if (_getLvlAgentCommand == null) {
                    _getLvlAgentCommand = new RelayCommand<object>((param) => OnGetLvlAgentCommand((param as string)));
                }
                return _getLvlAgentCommand;
            }
        }

        private ICommand _selectionChangedCommand;
        public ICommand SelectionChangedCommand {
            get {
                try {
                    return _selectionChangedCommand ?? new RelayCommand(() => OnSelectionChangedCommand());
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, ex.Message);
                }
                return null;
            }
        }

        private ICommand __DelCommand;

        public ICommand DelCommand {
            get {
                if (__DelCommand == null) {
                    __DelCommand = new RelayCommand<object>((param) => Del_Data((GetSettleInstantCardSetLstResult)param));
                }
                return __DelCommand;
            }
        }

        public RelayCommand<object> __ChangeWithdrawerCommand = null;
        public RelayCommand<object> ChangeWithdrawerCommand {
            get {
                if (__ChangeWithdrawerCommand == null) {
                    __ChangeWithdrawerCommand = new RelayCommand<object>((param) => OnChangeWithdrawerCommand(param));
                }
                return __ChangeWithdrawerCommand;
            }
        }

        private RelayCommand<object> __MoveNextCommand;
        public RelayCommand<object> MoveNextCommand {
            get {
                return __MoveNextCommand ??
                       (__MoveNextCommand =
                           new RelayCommand<object>((param) => MoveNext(param))
                       );
            }
        }
        #endregion

        #region public method
        public override void MoveNext() {
            base.MoveNext();
        }

        public override void Set_ViewModel() {

            FunctionCd = ViewModelCode.SETTLEINSTANTCARDSETLST;
            ModuleTitle = Lang.typeSETTLEINSTANTCARDSETLST_Core;
            TitleName = Lang.typeSETTLEINSTANTCARDSETLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {

            Preload_Data();
            Run_Base_Command(CommandLst.SearchCommand);

            base.Preload();
        }

        public override void Run_SearchCommand() {

            Load_Data();

            base.Run_SearchCommand();
        }

        public override void Run_ResetCommand() {
            Run_Base_Command(CommandLst.SearchCommand);

            base.Run_ResetCommand();
        }

        public override void Run_AddCommand() {

            Insert_Data();

            base.Run_AddCommand();
        }

        public override bool Before_SaveCommand() {

            List<string> duplicateCardList = new List<string>();

            if (SettleInstantCardSetLst.GetChange().Count == 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgNoChange);
                return false;
            }

            if (SettleInstantCardSetLst.GetChange().Any(x => string.IsNullOrEmpty(x.wInstantCodeIn))) {
                ShowMessage(DialogType.Caution, Lang.msgInfoInputMissing);
                return false;
            }

            if (SettleInstantCardSetLst.GetChange().Any(x => string.IsNullOrEmpty(x.wDesc))) {
                ShowMessage(DialogType.Caution, Lang.msgInfoInputMissing);
                return false;
            }

            if (SettleInstantCardSetLst.GetChange().Any(x => string.IsNullOrEmpty(x.wLineGrp) && x.RowID == 0)) {
                ShowMessage(DialogType.Caution, Lang.msgInfoInputMissing);
                return false;
            }

            if (SettleInstantCardSetLst.GetChange().Any(x => x.wCustomerRID == null)) {
                ShowMessage(DialogType.Caution, Lang.msgInfoInputMissing);
                return false;
            }

            foreach (var x in SettleInstantCardSetLst.GetChange()) {
                if (SettleInstantCardSetLst.Where(t => t.wInstantCodeIn == x.wInstantCodeIn && t.wLineGrp == x.wLineGrp && t.wLvlAgentCodeIn == x.wLvlAgentCodeIn).Count() > 1) {
                    if (!duplicateCardList.Where(l => l == x.wInstantAgentCode_Display).Any()) {
                        duplicateCardList.Add(x.wInstantAgentCode_Display);
                    }

                }
            }

            if (duplicateCardList.Count > 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgDuplicateAgent + " : " + string.Join(",", duplicateCardList.ToArray()));
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {

            Save_Data();

            base.Run_SaveCommand();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);

            if (pRtnType == PopupResultType.Success) {
                if (pFunctionCd == ViewModelCode.POPUPCUSTOMER) {
                    GetCustomerByAgentCodeInResult _data = (GetCustomerByAgentCodeInResult)pRtn.bData;

                    SelectedSettleInstantCard.wCustomerCName = _data.wCustCName;
                    SelectedSettleInstantCard.wCustomerRID = _data.RowID;
                }
            }
        }
        #endregion

        #region private method
        private async void Preload_Data() {
            try {
                GetSettleInstantCardSetLstRp _u = await __repository.GetSettleInstantCardSetLst(new GetSettleInstantCardSetLstRt() {
                    pType = ""
                });

                if (_u.wRecordCount > 0) {
                    __tmpCardLst = new DataList<GetSettleInstantCardSetLstResult>(_u.wLst);
                } else {
                    __tmpCardLst = new DataList<GetSettleInstantCardSetLstResult>();
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private async void Load_Data() {
            try {
                IsBusy = true;

                GetSettleInstantCardSetLstRp _u = await __repository.GetSettleInstantCardSetLst(new GetSettleInstantCardSetLstRt() {
                    pType = !string.IsNullOrEmpty(_spvm.UcList1VM.SelectedValue) ? _spvm.UcList1VM.SelectedValue : ""
                });

                if (_u.wRecordCount > 0) {
                    SettleInstantCardSetLst = new DataList<GetSettleInstantCardSetLstResult>(_u.wLst);
                    if (_spvm != null)
                        _spvm.ShowShortSearchPanel();
                } else {
                    SettleInstantCardSetLst = new DataList<GetSettleInstantCardSetLstResult>();
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void OnGetAgentCommand(string pInputAgentCode) {
            GetAgent(pInputAgentCode, false);
        }

        private void OnGetLvlAgentCommand(string pInputLvlAgentCode) {
            GetAgent(pInputLvlAgentCode, true);
        }

        private void GetAgent(string pAgentCode, bool IsLvlAgent) {

            if (SelectedSettleInstantCard != null) {

                if (IsLvlAgent) {
                    pAgentCode = pAgentCode ?? SelectedSettleInstantCard.wLvlAgentCode_Display;
                } else {
                    pAgentCode = pAgentCode ?? SelectedSettleInstantCard.wInstantAgentCode_Display;
                }

                if (!string.IsNullOrEmpty(pAgentCode)) {
                    if ((!IsLvlAgent && pAgentCode != __tmpAgentCode) || (IsLvlAgent && pAgentCode != __tmpLvlAgentCode)) {
                        GetAgentByAgentCodeUCRt _rt = new GetAgentByAgentCodeUCRt() {
                            pLineGrp = LoginInfo.wLineGrp,
                            pAgentCode = pAgentCode ?? "",
                            pAgentCodeIn = "",
                            pAgentType = "",
                            pCompNo = LoginInfo.wCompNo,
                            pLocation = LoginInfo.wLocation,
                            pUserRid = LoginInfo.wUserRid,
                            pIncludeTerminate = ""
                        };
                        GetAgentByAgentCodeUCRp _rtn = __brepository.GetAgentByAgentCodeUC(_rt);

                        if (_rtn.mAgentData != null) {
                            if (IsLvlAgent) {
                                SelectedSettleInstantCard.wLvlAgentCodeIn = _rtn.mAgentData.wAgentCodeIn;
                                SelectedSettleInstantCard.wLvlAgentCode_Display = _rtn.mAgentData.wAgentCode_Display;
                                __tmpLvlAgentCode = _rtn.mAgentData.wAgentCode_Display;
                            } else {
                                SelectedSettleInstantCard.wInstantCodeIn = _rtn.mAgentData.wAgentCodeIn;
                                SelectedSettleInstantCard.wInstantAgentCode_Display = _rtn.mAgentData.wAgentCode_Display;
                                __tmpAgentCode = _rtn.mAgentData.wAgentCode_Display;
                                SelectedSettleInstantCard.wCustomerCName = "";
                                SelectedSettleInstantCard.wCustomerRID = null;
                            }
                        } else {
                            if (IsLvlAgent) {
                                SelectedSettleInstantCard.wLvlAgentCodeIn = "";
                                SelectedSettleInstantCard.wLvlAgentCode_Display = "";
                                __tmpLvlAgentCode = "";
                            } else {
                                SelectedSettleInstantCard.wInstantCodeIn = "";
                                SelectedSettleInstantCard.wInstantAgentCode_Display = "";
                                __tmpAgentCode = "";
                            }
                        }
                    }
                } else {
                    if (IsLvlAgent) {
                        SelectedSettleInstantCard.wLvlAgentCodeIn = "";
                        SelectedSettleInstantCard.wLvlAgentCode_Display = "";
                        __tmpLvlAgentCode = "";
                    } else {
                        SelectedSettleInstantCard.wInstantCodeIn = "";
                        SelectedSettleInstantCard.wInstantAgentCode_Display = "";
                        __tmpAgentCode = "";
                    }
                }
            }
        }

        private async void Save_Data() {
            try {
                IsBusy = true;

                List<GetSettleInstantCardSetLstResult> _insertLst = new List<GetSettleInstantCardSetLstResult>();
                List<GetSettleInstantCardSetLstResult> _updateLst = new List<GetSettleInstantCardSetLstResult>();

                int? _errCode = 0;
                string _msg = string.Empty;

                DataList<GetSettleInstantCardSetLstResult> EditedData = SettleInstantCardSetLst.GetChange();
                foreach (var item in EditedData) {
                    item.wUpdBy = UpdateUserRid ?? 0;
                    item.wUpdDt = DateTime.UtcNow.AddHours(8);
                    if (!string.IsNullOrEmpty(item.wLineGrp)) {
                        if (!string.IsNullOrEmpty(item.wLvlAgentCodeIn)) {
                            item.wLevel = 2;
                        } else {
                            item.wLevel = 1;
                        }
                    } else {
                        item.wLevel = 0;
                    }

                    if (item.RowID == 0) {
                        _insertLst.Add(item);
                    } else {
                        _updateLst.Add(item);
                    }
                }

                if (_insertLst.Count() > 0) {
                    OnlyMsgRp _u = await __repository.SetSettleInstantCardSet(new SetSettleInstantCardSetRt() { pData = _insertLst.ToArray(), bMainCompNo = LoginInfo.wCompMainNo, bNonceToken = string.Empty });
                    _errCode = _u.ErrCode;
                    _msg = _u.msg;
                }

                if (_updateLst.Count() > 0) {
                    OnlyMsgRp _u = await __repository.SetSettleInstantCardSetProcess(new SetSettleInstantCardSetProcessRt() { pData = _updateLst.ToArray(), bMainCompNo = LoginInfo.wCompMainNo });
                    _errCode = _u.ErrCode;
                    _msg = _u.msg;
                }


                if (_errCode == 0) {
                    Preload_Data();
                    Load_Data();
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + _msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void Insert_Data() {
            SettleInstantCardSetLst.Add(new GetSettleInstantCardSetLstResult() {
                RowID = 0,
                wCompNo = 0,
                wCageCodeIn = string.Empty,
                wType = "INST_CARD",
                wUpdDt = DateTime.UtcNow.AddHours(8),
                wStatus = "O",
                wLvlAgentCodeIn = string.Empty,
                wDesc = string.Empty,
                wValue = string.Empty,
                wLineGrp = string.Empty
            });
        }

        private void OnSelectionChangedCommand() {
            if (SelectedSettleInstantCard != null) {
                __tmpAgentCode = string.IsNullOrEmpty(SelectedSettleInstantCard.wInstantAgentCode_Display) ? "" : SelectedSettleInstantCard.wInstantAgentCode_Display;
                __tmpLvlAgentCode = string.IsNullOrEmpty(SelectedSettleInstantCard.wLvlAgentCode_Display) ? "" : SelectedSettleInstantCard.wLvlAgentCode_Display;
            } else {
                __tmpAgentCode = "";
                __tmpLvlAgentCode = "";
            }
        }

        private void OnChangeWithdrawerCommand(object pData) {

            if (pData != null) {
                SelectedSettleInstantCard = (GetSettleInstantCardSetLstResult)pData;
            }

            if (SelectedSettleInstantCard != null && !string.IsNullOrEmpty(SelectedSettleInstantCard.wInstantCodeIn)) {
                ModelBase _param = new ModelBase() {
                    bData = SelectedSettleInstantCard.wInstantCodeIn,
                    bFunctionCd = ViewModelCode.POPUPCUSTOMER
                };

                CreatePopup(typeof(RollsMary.Settlement.View.Popup.PopupCustomerLstView), "ChangeWithdrawer", _param);
            } else {
                ShowMessage(DialogType.Caution, Lang.txtMsgInfoPlsInput + Lang.txtInstantCommCard);
            }
        }

        private void Del_Data(GetSettleInstantCardSetLstResult pItem) {
            SettleInstantCardSetLst.Remove(pItem);
        }
        #endregion
    }
}
