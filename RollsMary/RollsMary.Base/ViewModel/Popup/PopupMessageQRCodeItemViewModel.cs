using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Windows;
using System.Windows.Input;
using System.Windows.Media;

namespace RollsMary.Base.ViewModel.Popup {
    public class PopupMessageQRCodeItemViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            //GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AgentViewModel>(TypeKey);
        }



        //Data Binding


        private ObservableCollection<Share.Models.SUNAppQRCodeDtlModel> _QRCodeDtlList = new ObservableCollection<Share.Models.SUNAppQRCodeDtlModel>();
        public ObservableCollection<Share.Models.SUNAppQRCodeDtlModel> QRCodeDtlList {
            get { return _QRCodeDtlList; }
            set { Set(() => QRCodeDtlList, ref _QRCodeDtlList, value); }
        }

        private Share.Models.SUNAppQRCodeDtlModel _QRCodeDtl;
        public Share.Models.SUNAppQRCodeDtlModel QRCodeDtl {
            get { return _QRCodeDtl; }
            set {
                Set(() => QRCodeDtl, ref _QRCodeDtl, value);
            }
        }
        
    }
}