using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;

using System;
using System.Collections.ObjectModel;

namespace RollsMary.Base.ViewModel.UserControls {
    public class UcFlowViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcFlowViewModel>(TypeKey);
        }

        public delegate void ViewChangeHandler(object sender, EventArgs e, bool IsNew);
        public event ViewChangeHandler ViewChange;

        private ObservableCollection<GetFlowSetResult> __FlowSetData;
        public ObservableCollection<GetFlowSetResult> FlowSetData { get { return __FlowSetData; } set { Set(() => FlowSetData, ref __FlowSetData, value); } }

        private RelayCommand<object> __Flow_PopPageCommand;
        public RelayCommand<object> Flow_PopPageCommand {
            get {
                if (__Flow_PopPageCommand == null) {
                    __Flow_PopPageCommand = new RelayCommand<object>((param) => Pop_Page(param, false));
                }
                return __Flow_PopPageCommand;
            }
        }

        private RelayCommand<object> __NewCommand;
        public RelayCommand<object> NewCommand {
            get {
                if (__NewCommand == null) {
                    __NewCommand = new RelayCommand<object>((param) => Pop_Page(param, true));
                }
                return __NewCommand;
            }
        }

        private void Pop_Page(object pValue, bool IsNew) {
            ViewChange(pValue, new EventArgs(), IsNew);
        }

    }



}