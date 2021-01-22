using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.UserControls {

    public class UcAgentLabelListViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcAgentLabelListViewModel>(TypeKey);
        }

        //Constructor
        public UcAgentLabelListViewModel() {
        }

        #region getters and setters        





        private SelectionList<Option> _labels;

        public SelectionList<Option> Labels {
            get { return _labels; }
            set {
                Set(() => Labels, ref _labels, value);
            }
        }

        private ICommand _selectAllCommand;
        public ICommand SelectAllCommand {
            get {
                if (_selectAllCommand == null) {
                    _selectAllCommand = new RelayCommand(() => Labels.SelectAll());
                }
                return _selectAllCommand;
            }
        }

        private ICommand _unselectAllCommand;
        public ICommand UnselectAllCommand {
            get {
                if (_unselectAllCommand == null) {
                    _unselectAllCommand = new RelayCommand(() => Labels.UnselectAll());
                }
                return _unselectAllCommand;
            }
        }
        #endregion getters and setters

        #region public functions
        #endregion public functions

        #region private functions
        #endregion private functions




        public string ToString() {
            string _str = string.Empty;
            return _str;
        }


        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCAGENTLABELLIST;
            ModuleTitle = "Uc Agent Label List";

            base.Set_ViewModel();
        }

        public void SetLabels(List<Option> list) {
            Labels = new SelectionList<Option>(list);
        }

        public void Reset() {
        }
    }
}