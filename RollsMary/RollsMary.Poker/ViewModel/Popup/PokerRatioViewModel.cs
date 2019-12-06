using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Poker.Service;
using RollsMary.Share.Global.Constants;
using System;

namespace RollsMary.Poker.ViewModel.Popup {
    public class PokerRatioViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        private IPokerRepository __repository;

        public PokerRatioViewModel(IPokerRepository pRepository) { __repository = pRepository; }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POKERRATIOVIEW;

            base.Set_ViewModel();
        }

        public override void Preload() {

            base.Preload();
            LoadData();
        }

        private async void LoadData() {
            try {
                //GenPokerInsuranceRatioLstRp _rp = await __repository.GenPokerInsuranceRatioLstAsync(new GenPokerInsuranceRatioLstRt() {
                //    pPokerTranRid = (ParamIn == null) ? -1 : ParamIn.bRowID,
                //});
                //if (_rp.msg == "OK") {
                //    OldPokerInsuranceRatioLst = new DataList<GenPokerInsuranceRatioResult>(_rp.wLst);
                //}
            } catch (Exception) {

                throw;

            } finally {
                IsBusy = false;
            }
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetBPlayTranAgentResult>(pListView);
        //}

        #region UC

        private UcAgentViewModel __UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (__UcAgentVM == null) {
                    __UcAgentVM = new UcAgentViewModel(this.FunctionCd) { isVisCName = System.Windows.Visibility.Collapsed };
                    __UcAgentVM.PropertyChanged += UcAgentVM_PropertyChanged;
                }
                return __UcAgentVM;
            }
        }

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

        //private ICommand __DelCommand;
        //public ICommand DelCommand {
        //    get {
        //        if (__DelCommand == null) {
        //            __DelCommand = new RelayCommand<object>((param) => Del_Data((GenPokerInsuranceRatioResult)param));
        //        }
        //        return __DelCommand;
        //    }
        //}
        #endregion

        #region Data Binding

        //private DataList<GenPokerInsuranceRatioResult> __PokerInsuranceRatioLst = new DataList<GenPokerInsuranceRatioResult>();

        //public DataList<GenPokerInsuranceRatioResult> PokerInsuranceRatioLst { get { return __PokerInsuranceRatioLst; } set { Set(() => PokerInsuranceRatioLst, ref __PokerInsuranceRatioLst, value); } }

        //private DataList<GenPokerInsuranceRatioResult> __OldPokerInsuranceRatioLst;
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

        private void UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            if (e.PropertyName == "wAgentCodeIn") {
                if (sender != null) {
                    //if (UcAgentVM.wAgentCodeIn != null) {
                    //    if (PokerInsuranceRatioLst == null) {
                    //        PokerInsuranceRatioLst = new DataList<GenPokerInsuranceRatioResult>();
                    //        if (OldPokerInsuranceRatioLst != null) {
                    //            if (OldPokerInsuranceRatioLst.Where(q => q.AgentCodeIn == UcAgentVM.wAgentCodeIn).Any() && OldPokerInsuranceRatioLst.Where(q => q.AgentCodeIn == UcAgentVM.wAgentCodeIn).FirstOrDefault().RecordState != "I") {
                    //                PokerInsuranceRatioLst.Add(new GenPokerInsuranceRatioResult() {
                    //                    AgentCodeIn = UcAgentVM.wAgentCodeIn,
                    //                    AgentCode_Display = UcAgentVM.wAgentCode_DisPlay,
                    //                    AgentCName = UcAgentVM.wAgentCName,
                    //                    Ratio = 0,
                    //                    RecordState = "U"
                    //                });
                    //            } else {
                    //                PokerInsuranceRatioLst.Add(new GenPokerInsuranceRatioResult() {
                    //                    AgentCodeIn = UcAgentVM.wAgentCodeIn,
                    //                    AgentCode_Display = UcAgentVM.wAgentCode_DisPlay,
                    //                    AgentCName = UcAgentVM.wAgentCName,
                    //                    Ratio = 0,
                    //                    RecordState = "I"
                    //                });
                    //            }
                    //        }
                    //    }

                    //    if (PokerInsuranceRatioLst != null && !PokerInsuranceRatioLst.Where(q => q.AgentCode_Display == UcAgentVM.wAgentCode_DisPlay).Any()) {

                    //        if (OldPokerInsuranceRatioLst.Where(q => q.AgentCodeIn == UcAgentVM.wAgentCodeIn).Any() && OldPokerInsuranceRatioLst.Where(q => q.AgentCodeIn == UcAgentVM.wAgentCodeIn).FirstOrDefault().RecordState != "I") {
                    //            PokerInsuranceRatioLst.Add(new GenPokerInsuranceRatioResult() {
                    //                AgentCodeIn = UcAgentVM.wAgentCodeIn,
                    //                AgentCode_Display = UcAgentVM.wAgentCode_DisPlay,
                    //                AgentCName = UcAgentVM.wAgentCName,
                    //                Ratio = 0,
                    //                RecordState = "U"
                    //            });
                    //        } else {
                    //            PokerInsuranceRatioLst.Add(new GenPokerInsuranceRatioResult() {
                    //                AgentCodeIn = UcAgentVM.wAgentCodeIn,
                    //                AgentCode_Display = UcAgentVM.wAgentCode_DisPlay,
                    //                AgentCName = UcAgentVM.wAgentCName,
                    //                Ratio = 0,
                    //                RecordState = "I"
                    //            });
                    //        }
                    //    }

                    //}

                    //UcAgentVM.Reset();
                }
            }
        }


        #endregion

        #region Function

        //private void Del_Data(GenPokerInsuranceRatioResult pItem) {
        //    PokerInsuranceRatioLst.Remove(pItem);
        //}

        public override void PopupClose(bool pResult = false) {
            //if (PokerInsuranceRatioLst != null) {
            //    ParamOut = new ModelBase() { bData = PokerInsuranceRatioLst.ToList() };
            //}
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
