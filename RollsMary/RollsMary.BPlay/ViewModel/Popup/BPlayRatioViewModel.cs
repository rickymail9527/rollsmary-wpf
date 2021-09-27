using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;

using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Resources;
using RollsMary.BPlay.Service;
using RollsMary.BPlay.BPlayService;


using RollsMary.Share.Global.Constants;

using System.Collections.ObjectModel;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;
using System;
using RollsMary.Share.Models;

namespace RollsMary.BPlay.ViewModel.Popup {
    public class BPlayRatioViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        private IBPlayRepository __repository;

        public BPlayRatioViewModel(IBPlayRepository pRepository) { __repository = pRepository; }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.BPLAY_RATIO;

            base.Set_ViewModel();
        }

        public override void Preload() {

            if (ParamIn != null) {
                BPlayTranRatioData = new ObservableCollection<GetBPlayTranAgentResult>((List<GetBPlayTranAgentResult>)ParamIn.bData);
                

                foreach (var item in BPlayTranRatioData) {
                    if (item.wAgentCodeIn == ParamIn.bAgentCodeIn) {
                        item.CanDel = false;    
                    } else {
                        item.CanDel = true;
                    }
                    
                }
            }
            base.Preload();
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

        private ICommand __DelCommand;
        public ICommand DelCommand {
            get {
                if (__DelCommand == null) {
                    __DelCommand = new RelayCommand<object>((param) => Del_Data((GetBPlayTranAgentResult)param));
                }
                return __DelCommand;
            }
        }
        #endregion

        #region Data Binding

        private ObservableCollection<GetBPlayTranAgentResult> __BPlayTranRatioData = new ObservableCollection<GetBPlayTranAgentResult>();
        public ObservableCollection<GetBPlayTranAgentResult> BPlayTranRatioData { get { return __BPlayTranRatioData; } set { Set(() => BPlayTranRatioData, ref __BPlayTranRatioData, value); } }

        #endregion

        #region Event

        private void UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            if (e.PropertyName == "wAgentCodeIn") {
                if (sender != null) {
                    if (UcAgentVM.wAgentCodeIn != null) {
                        if (!BPlayTranRatioData.Where(q => q.wAgentCodeIn == UcAgentVM.wAgentCodeIn).Any()) {

                            BPlayTranRatioData.Add(new GetBPlayTranAgentResult() {
                                CanDel = true,
                                RowID = 0,
                                wBPlayTranRID = 0,
                                wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                wAgentCode = UcAgentVM.wAgentCode,
                                wParticipantType = "",
                                wParticipantName = "",
                                wRatio = 0,
                                wShareRatio = 0,
                                wCommRate = 0,
                                wCName = UcAgentVM.wAgentCName,
                                wAgentCode_Display = UcAgentVM.wAgentCode_DisPlay
                            });
                        }
                        UcAgentVM.Reset();
                    }
                }
            }
        }

        #endregion

        #region Function

        private void Del_Data(GetBPlayTranAgentResult pItem) {
            BPlayTranRatioData.Remove(pItem);
        }

        public override void PopupClose(bool pResult = false) {
            ParamOut = new ModelBase() { bData = BPlayTranRatioData.ToList() };
            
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