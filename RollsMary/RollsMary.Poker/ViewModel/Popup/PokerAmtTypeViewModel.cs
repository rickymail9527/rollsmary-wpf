using GalaSoft.MvvmLight.Command;
using RollsMary.Poker.PokerService;
using RollsMary.Poker.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Poker.ViewModel.Popup {
    public class PokerAmtTypeViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        private IPokerRepository __repository;

        public PokerAmtTypeViewModel(IPokerRepository pRepository) { __repository = pRepository; }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POKERAMTTYPEVIEW;

            base.Set_ViewModel();
        }

        public override void Preload() {

            base.Preload();
            LoadData();
        }

        public override bool Before_SaveCommand() {

            foreach (GetPokerTranAgentCapitalLstResult item in PokerTranAgentCapitalLst) {
                if (item.RecordState == "I") {
                    if (ParamIn.bType == "ChipAmtType") {
                        if (string.IsNullOrEmpty(item.AmtType)) {
                            ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                            return false;
                        }
                        if (item.Amt <= 0) {
                            ShowMessage(DialogType.Caution, Lang.global_msgErrAmountSmallerThanZero);
                            return false;
                        }

                    } else {
                        if (string.IsNullOrEmpty(item.AmtType) || string.IsNullOrEmpty(item.LeaveAction)) {
                            ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                            return false;
                        }
                        if (item.Amt <= 0) {
                            ShowMessage(DialogType.Caution, Lang.global_msgErrAmountSmallerThanZero);
                            return false;
                        }
                    }
                }
            }






            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        private async void LoadData() {
            try {

                if (ParamIn.bData != null) {

                    var __obj = ParamIn.bData as GetPokerTranAgentLstResult;
                    GetPokerTranAgentCapitalLstRp _rp = await __repository.GetPokerTranAgentCapitalLstAsync(new GetPokerTranAgentCapitalLstRt() {
                        pPokerTranRID = (ParamIn == null) ? -1 : (long)__obj.PokerTranRID
                    });


                    GetPokerChipAmtAndLeaveAmtTypeRp _rp2 = await __repository.GetPokerChipAmtAndLeaveAmtTypeAsync();
                    Share.Global.OptionLst.Poker.PokerAmtTypeOptLst.Options.Clear();
                    Share.Global.OptionLst.Poker.PokerLeaveActionTypeOptLst.Options.Clear();
                    if (_rp2.msg == "OK" && _rp2.msg == "OK") {
                        if (ParamIn.bType == "ChipAmtType") {
                            GridViewWidth = 370;
                            LeaveActionTypeColumnWidth = 0;
                            PokerTranAgentCapitalLst = new DataList<GetPokerTranAgentCapitalLstResult>(_rp.wLst.Where(x => x.PokerAgentRollRID == __obj.PokerAgentRollRID && x.RecType == "CAPITAL"));
                            foreach (GetPokerChipAmtAndLeaveAmtTypeResult item in _rp2.wLst) {
                                if (item.RecType == "POKER_CAPITAL_TYPE") {
                                    Share.Global.OptionLst.Poker.PokerAmtTypeOptLst.Options.Add(new Option { Title = item.Title, Key = item.RecCode });
                                }
                            }
                        } else {
                            GridViewWidth = 520;
                            LeaveActionTypeColumnWidth = 150;
                            PokerTranAgentCapitalLst = new DataList<GetPokerTranAgentCapitalLstResult>(_rp.wLst.Where(x => x.PokerAgentRollRID == __obj.PokerAgentRollRID && x.RecType == "LEAVE"));
                            foreach (GetPokerChipAmtAndLeaveAmtTypeResult item in _rp2.wLst) {
                                if (item.RecType == "POKER_LEAVE_TYPE") {
                                    Share.Global.OptionLst.Poker.PokerAmtTypeOptLst.Options.Add(new Option { Title = item.Title, Key = item.RecCode });
                                } else if (item.RecType == "POKER_LEAVE_ACTION") {
                                    Share.Global.OptionLst.Poker.PokerLeaveActionTypeOptLst.Options.Add(new Option { Title = item.Title, Key = item.RecCode });
                                }
                            }
                        }
                        PokerChipAmtAndLeaveAmtTypeLst = new DataList<GetPokerChipAmtAndLeaveAmtTypeResult>(_rp2.wLst);

                    }
                }
            } catch (Exception) {

                throw;

            } finally {
                IsBusy = false;
            }
        }

        private async void SaveData() {
            SetProcessPokerTranAgentRp __rp = new SetProcessPokerTranAgentRp();
            try {
                IsBusy = true;
                var __AgentData = ParamIn.bData as GetPokerTranAgentLstResult;
                SetProcessPokerTranAgentRt pRt = new SetProcessPokerTranAgentRt();
                List<SetProcessPokerTranAgentItem> __AgentListItem = new List<SetProcessPokerTranAgentItem>();
                List<AmtItem> __ChipAmtItem = new List<AmtItem>();
                List<AmtItem> __TableChipAmtItem = new List<AmtItem>();

                List<GetPokerTranAgentCapitalLstResult> __TempPokerTranAgentCapitalLst = new List<GetPokerTranAgentCapitalLstResult>();

                if (ParamIn.bData != null) {
                    __AgentListItem.Add(new SetProcessPokerTranAgentItem {
                        PokerTranAgentRollRID=__AgentData.PokerTranAgentRollRID,
                        PokerAgentRollRID = __AgentData.PokerAgentRollRID,
                        AgentCodeIn = __AgentData.AgentCodeIn,
                        AuthAgentCodeIn = __AgentData.AuthAgentCodeIn,
                        SysRemark = __AgentData.SysRemark,
                        SMSRemark = __AgentData.SMSRemark,
                        StartDT = __AgentData.StartDT,
                        EndDT = __AgentData.EndDT,
                        RecStage = __AgentData.RecStage,
                        UpdBy = __AgentData.UpdBy,
                        UpdDT = __AgentData.UpdDT
                    }
                        );
                }

                if (PokerTranAgentCapitalLst.Count() > 0) {
                    __TempPokerTranAgentCapitalLst.AddRange(PokerTranAgentCapitalLst);
                }

                if (DeletedPokerTranAgentCapitalLst.Count() > 0) {
                    __TempPokerTranAgentCapitalLst.AddRange(DeletedPokerTranAgentCapitalLst);
                }

                foreach (GetPokerTranAgentCapitalLstResult item in __TempPokerTranAgentCapitalLst) {
                    if (ParamIn.bType == "ChipAmtType" && item.RecordState == "I") {
                        __ChipAmtItem.Add(new AmtItem {
                            PokerAgentRollCapitalRID = item.PokerAgentRollCapitalRID,
                            SeqNo = item.SeqNo,
                            CrtDate = item.CrtDate,
                            Amount = item.Amt,
                            Type = item.AmtType,
                            LeaveAction = item.LeaveAction,
                            VoidBy = 0,
                            VoidDT = null,
                            RecordState = item.RecordState
                        });
                    } else if (ParamIn.bType == "ChipAmtType" && item.RecordState == "D") {
                        __ChipAmtItem.Add(new AmtItem {
                            PokerAgentRollCapitalRID = item.PokerAgentRollCapitalRID,
                            SeqNo = item.SeqNo,
                            CrtDate = item.CrtDate,
                            Amount = item.Amt,
                            Type = item.AmtType,
                            LeaveAction = item.LeaveAction,
                            VoidBy = base.UpdateUserRid,
                            VoidDT = DateTime.Now.AddHours(8),
                            RecordState = item.RecordState
                        });

                    } else if (ParamIn.bType == "TableChipAmtType" && item.RecordState == "I") {
                        __TableChipAmtItem.Add(new AmtItem {
                            PokerAgentRollCapitalRID = item.PokerAgentRollCapitalRID,
                            SeqNo = item.SeqNo,
                            CrtDate = item.CrtDate,
                            Amount = item.Amt,
                            Type = item.AmtType,
                            LeaveAction = item.LeaveAction,
                            VoidBy = 0,
                            VoidDT = null,
                            RecordState = item.RecordState
                        });
                    } else if (ParamIn.bType == "TableChipAmtType" && item.RecordState == "D") {
                        __TableChipAmtItem.Add(new AmtItem {
                            PokerAgentRollCapitalRID = item.PokerAgentRollCapitalRID,
                            SeqNo = item.SeqNo,
                            CrtDate = item.CrtDate,
                            Amount = item.Amt,
                            Type = item.AmtType,
                            LeaveAction = item.LeaveAction,
                            VoidBy = base.UpdateUserRid,
                            VoidDT = DateTime.Now.AddHours(8),
                            RecordState = item.RecordState
                        });
                    }

                    // pRt.MainCompNo = LoginInfo.wCompNo;
                }
                pRt.PokerTranRID = __AgentData.PokerTranRID;
                pRt.PokaiAppRID = __AgentData.PokaiAppRID;
                pRt.pTableRID = __AgentData.TableRID;
                pRt.pRecStage = __AgentData.RecStage;
                pRt.pAgentList = __AgentListItem.ToArray();
                pRt.pChipAmtList = __ChipAmtItem.ToArray();
                pRt.pTableChipAmtList = __TableChipAmtItem.ToArray();

                __rp = await __repository.SetProcessPokerTranAgentAsync(pRt);


                if (__rp.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    base.Run_CloseCommand(true);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + __rp.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
            } finally {
                IsBusy = false;
            }


            Run_CloseCommand(PopupResultType.Success);
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetBPlayTranAgentResult>(pListView);
        //}

        #region UC

        #endregion

        #region Command
        protected RelayCommand __SubmitCommand;
        public RelayCommand SubmitCommand {
            get {
                return __SubmitCommand ??
                       (__SubmitCommand =
                           new RelayCommand(() => PopupClose(true))
                       );
            }
        }

        protected RelayCommand __CancelCommand;
        public RelayCommand CancelCommand {
            get {
                return __CancelCommand ??
                       (__CancelCommand =
                           new RelayCommand(() => PopupClose(false))
                       );
            }
        }

        private ICommand __DelCommand;
        public ICommand DelCommand {
            get {
                if (__DelCommand == null) {
                    __DelCommand = new RelayCommand<object>((param) => Del_Data((GetPokerTranAgentCapitalLstResult)param));
                }
                return __DelCommand;
            }
        }

        private ICommand __AddNewItemCommand;
        public ICommand AddNewItemCommand {
            get {
                if (__AddNewItemCommand == null) {
                    __AddNewItemCommand = new RelayCommand<object>((param) => AddNewItem(param));
                }
                return __AddNewItemCommand;
            }
        }


        #endregion

        #region Data Binding

        private DataList<GetPokerTranAgentCapitalLstResult> __PokerTranAgentCapitalLst;
        public DataList<GetPokerTranAgentCapitalLstResult> PokerTranAgentCapitalLst {
            get {
                if (__PokerTranAgentCapitalLst == null) {
                    __PokerTranAgentCapitalLst = new DataList<GetPokerTranAgentCapitalLstResult>();
                }
                return __PokerTranAgentCapitalLst;
            }
            set { Set(() => PokerTranAgentCapitalLst, ref __PokerTranAgentCapitalLst, value); }
        }

        private DataList<GetPokerTranAgentCapitalLstResult> __DeletedPokerTranAgentCapitalLst;
        public DataList<GetPokerTranAgentCapitalLstResult> DeletedPokerTranAgentCapitalLst {
            get {
                if (__DeletedPokerTranAgentCapitalLst == null) {
                    __DeletedPokerTranAgentCapitalLst = new DataList<GetPokerTranAgentCapitalLstResult>();
                }
                return __DeletedPokerTranAgentCapitalLst;
            }
            set { Set(() => DeletedPokerTranAgentCapitalLst, ref __DeletedPokerTranAgentCapitalLst, value); }
        }


        private DataList<GetPokerChipAmtAndLeaveAmtTypeResult> __PokerChipAmtAndLeaveAmtTypeLst;
        public DataList<GetPokerChipAmtAndLeaveAmtTypeResult> PokerChipAmtAndLeaveAmtTypeLst {
            get {
                if (__PokerChipAmtAndLeaveAmtTypeLst == null) {
                    __PokerChipAmtAndLeaveAmtTypeLst = new DataList<GetPokerChipAmtAndLeaveAmtTypeResult>();
                }
                return __PokerChipAmtAndLeaveAmtTypeLst;
            }
            set { Set(() => PokerChipAmtAndLeaveAmtTypeLst, ref __PokerChipAmtAndLeaveAmtTypeLst, value); }
        }

        private double __GridViewWidth;
        public double GridViewWidth {
            get {

                return __GridViewWidth;
            }
            set {
                Set(() => GridViewWidth, ref __GridViewWidth, value);
            }
        }

        private double __LeaveActionTypeColumnWidth;
        public double LeaveActionTypeColumnWidth {
            get {

                return __LeaveActionTypeColumnWidth;
            }
            set {
                Set(() => LeaveActionTypeColumnWidth, ref __LeaveActionTypeColumnWidth, value);
            }
        }


        //public DataList<GenPokerInsuranceRatioResult> OldPokerInsuranceRatioLst {
        //    get {
        //        if (__OldPokerInsuranceRatioLst == null) {
        //            __OldPokerInsuranceRatioLst = new DataList<GenPokerInsuranceRatioResult>();
        //        }
        //        return __OldPokerInsuranceRatioLst;
        //    }
        //    set { Set(() => OldPokerInsuranceRatioLst, ref __OldPokerInsuranceRatioLst, value); }
        //}

        #endregion

        #region Event
        #endregion

        #region Function

        private void Del_Data(GetPokerTranAgentCapitalLstResult pItem) {
            if (pItem.RecordState != "I") {
                pItem.RecordState = "D";
                DeletedPokerTranAgentCapitalLst.Add(pItem);
            }
            PokerTranAgentCapitalLst.Remove(pItem);
        }

        private void AddNewItem(Object pItem) {
            PokerTranAgentCapitalLst.Add(new GetPokerTranAgentCapitalLstResult { PokerAgentRollCapitalRID = 0, SeqNo = 1, CrtDate = DateTime.Now.AddHours(8), Amt = 0, AmtType = "", LeaveAction = "", RecordState = "I" });
        }

        public override void PopupClose(bool pResult = false) {
            if (PokerTranAgentCapitalLst != null) {
                ParamOut = new ModelBase() { bData = PokerTranAgentCapitalLst.ToList() };
            }
            base.PopupClose(pResult);
        }

        #endregion

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            base.Cleanup();
        }
    }
}
