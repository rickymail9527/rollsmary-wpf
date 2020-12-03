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
    public class PopupAgentRelatedOutstandingItemViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            //GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AgentViewModel>(TypeKey);
        }
        //Data Binding


        private ObservableCollection<Model.AgentRelatedOutstandingItemModel> _OutstandingItemList = new ObservableCollection<Model.AgentRelatedOutstandingItemModel>();
        public ObservableCollection<Model.AgentRelatedOutstandingItemModel> OutstandingItemList {
            get { return _OutstandingItemList; }
            set { Set(() => OutstandingItemList, ref _OutstandingItemList, value); }
        }

        private RelayCommand<object> _PopPageCommand;
        public RelayCommand<object> PopPageCommand {
            get {
                if (_PopPageCommand == null) {
                    _PopPageCommand = new RelayCommand<object>((param) => Pop_Page(param));
                }
                return _PopPageCommand;
            }
        }

        private void Pop_Page(object pValue) {
            string _pPage = (pValue as object[])[0].ToString();
            string _pAgentCodeIn = (pValue as object[])[1].ToString();

            switch (_pPage) {
                case "AgentSummary":
                    CreatePopup_AgentSummary(_pAgentCodeIn);
                    break;                
            }
        }
    }
}