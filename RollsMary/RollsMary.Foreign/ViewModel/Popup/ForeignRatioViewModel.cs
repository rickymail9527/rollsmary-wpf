using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Foreign.ForeignService;
using RollsMary.Foreign.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Foreign.ViewModel.Popup {
    public class ForeignRatioViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ForeignRatioViewModel>(TypeKey);
        }

        private IForeignRepository __repository;

        public ForeignRatioViewModel(IForeignRepository pRepository) { __repository = pRepository; }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.FOREIGNRATIO;

            base.Set_ViewModel();
        }

        public override void Preload() {

            if (ParamIn != null) {
                ForeignTranRatioData = new ObservableCollection<GetForeignTranAgentResult>((List<GetForeignTranAgentResult>)ParamIn.bData);


                foreach (var item in ForeignTranRatioData) {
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
        //    base.Base_ListViewExport<GetForeignTranAgentResult>(pListView);
        //}

        #region UC

        private UcAgentViewModel __UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (__UcAgentVM == null) {
                    __UcAgentVM = new UcAgentViewModel() { isVisCName = System.Windows.Visibility.Collapsed };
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
                    __DelCommand = new RelayCommand<object>((param) => Del_Data((GetForeignTranAgentResult)param));
                }
                return __DelCommand;
            }
        }
        #endregion

        #region Data Binding

        private ObservableCollection<GetForeignTranAgentResult> __ForeignTranRatioData = new ObservableCollection<GetForeignTranAgentResult>();
        public ObservableCollection<GetForeignTranAgentResult> ForeignTranRatioData { get { return __ForeignTranRatioData; } set { Set(() => ForeignTranRatioData, ref __ForeignTranRatioData, value); } }

        #endregion

        #region Event

        private void UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {

            if (e.PropertyName == "wAgentCodeIn") {
                if (sender != null) {
                    if (UcAgentVM.wAgentCodeIn != null) {
                        if (!ForeignTranRatioData.Where(q => q.wAgentCodeIn == UcAgentVM.wAgentCodeIn).Any()) {

                            ForeignTranRatioData.Add(new GetForeignTranAgentResult() {
                                CanDel = true,
                                RowID = 0,
                                wForeignTranRID = 0,
                                wAgentCodeIn = UcAgentVM.wAgentCodeIn,
                                wAgentCode = UcAgentVM.wAgentCode,
                                wParticipantType = "",
                                wParticipantName = "",
                                wRatio = 0,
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

        private void Del_Data(GetForeignTranAgentResult pItem) {
            ForeignTranRatioData.Remove(pItem);
        }

        public override void PopupClose(bool pResult = false) {
            ParamOut = new ModelBase() { bData = ForeignTranRatioData.ToList() };

            base.PopupClose(pResult);
        }

        #endregion



    }

}