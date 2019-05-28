using GalaSoft.MvvmLight.Command;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.Popup {
    public class PopupDeviceSelectorViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupDeviceSelectorViewModel>(TypeKey);
        }

        public PopupDeviceSelectorViewModel() {
            //Set ViewModel Setting
            FunctionCd = Share.Global.Constants.ViewModelCode.DEVICESELECTOR;
            ModuleTitle = Lang.btnVIP3BOAuth;
        }

        #region  Command
        private ICommand __selectDeviceCommand;

        public ICommand SelectDeviceCommand {
            get {
                if (__selectDeviceCommand == null) {
                    __selectDeviceCommand = new RelayCommand<object>((param) => OnSelectDeviceCommand(param));
                }
                return __selectDeviceCommand;
            }
        }

        private void OnSelectDeviceCommand(object pRecord) {
            if (pRecord is DeviceModel) {
                ParamOut = new ModelBase() { bData = pRecord, bType = ParamIn.bType };
                Run_CloseCommand(PopupResultType.Success);
            }
        }

        #endregion

        #region Getter And Setter

        private ObservableCollection<DeviceModel> __deviceList = new ObservableCollection<DeviceModel>(SysInfo.DeviceLst);
        public ObservableCollection<DeviceModel> DeviceList { get { return __deviceList; } set { Set(() => DeviceList, ref __deviceList, value); } }

        #endregion

    }


}
