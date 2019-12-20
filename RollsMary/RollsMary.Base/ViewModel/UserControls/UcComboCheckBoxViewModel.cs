using GalaSoft.MvvmLight.Command;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.UserControls {
    public class UcComboCheckBoxViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcListViewModel>(TypeKey);
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCLIST;
            ModuleTitle = "Uc List";
        }

        private List<Option> _ItemList;
        public List<Option> ItemList {
            get { return _ItemList; }
            set {
                Set(() => ItemList, ref _ItemList, value);
                ComboCheckBoxlst = new List<UcComboCheckBoxItem>();
                if (ItemList != null) {
                    foreach (var item in ItemList) {
                        ComboCheckBoxlst.Add(new UcComboCheckBoxItem {
                            IsChecked = false,
                            Key = item.Key,
                            Title = item.Title
                        });

                    }
                }


            }
        }

        private List<UcComboCheckBoxItem> _ComboCheckBoxlst;
        public List<UcComboCheckBoxItem> ComboCheckBoxlst {
            get { return _ComboCheckBoxlst; }
            set {
                Set(() => ComboCheckBoxlst, ref _ComboCheckBoxlst, value);
            }
        }

        private string _SelectedKey;
        public string SelectedKey {
            get { return _SelectedKey; }
            set {
                Set(() => SelectedKey, ref _SelectedKey, value);
            }
        }

        private string _SelectedTitle;
        public string SelectedTitle {
            get { return _SelectedTitle; }
            set {
                Set(() => SelectedTitle, ref _SelectedTitle, value);
            }
        }

        private ICommand _ItemCheckedCommand;
        public ICommand ItemCheckedCommand {
            get {
                if (_ItemCheckedCommand == null) {
                    _ItemCheckedCommand = new RelayCommand(() => OnItemCheckCommand());
                }
                return _ItemCheckedCommand;
            }
        }



        private void OnItemCheckCommand() {
            SelectedKey = string.Empty;

            SelectedTitle = string.Empty;

            foreach (var item in ComboCheckBoxlst.Where(x => x.IsChecked.Equals(true))) {

                SelectedKey = SelectedKey != string.Empty ? SelectedKey + ", " + item.Key : SelectedKey + item.Key;
                SelectedTitle = SelectedTitle != string.Empty ? SelectedTitle + ", " + item.Title : SelectedTitle + item.Title;

            }

        }


    }


    public class UcComboCheckBoxItem {
        public bool IsChecked { get; set; }
        public string Key { get; set; }
        public string Title { get; set; }



    }

}



