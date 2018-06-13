using GalaSoft.MvvmLight;
using GalaSoft.MvvmLight.Command;
using Microsoft.Win32;
using RollsMary.Share;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;
using System.Windows;

namespace BuildConnectionStringFile.ViewModel {

    public class MainViewModel : ViewModelBase {
        private List<ConnectionStringModel> __connectionStringLst;
        private RelayCommand<object> __onCloseCommand;
        private RelayCommand<object> __onOpenCommand;
        private RelayCommand<object> __onSaveCommand;
        private SymCryptography __symCrpt = new SymCryptography(SymCryptography.ServiceProviderEnum.AES) { Salt = DbLang.wSalt };

        public List<ConnectionStringModel> ConnectinoStringLst {
            get { return __connectionStringLst; }
            set { Set(() => ConnectinoStringLst, ref __connectionStringLst, value); }
        }

        public RelayCommand<object> OnCloseCommand {
            get {
                if (__onCloseCommand == null) {
                    __onCloseCommand = new RelayCommand<object>((param) => OnClose(param));
                }
                return __onCloseCommand;
            }
        }

        public RelayCommand<object> OnOpenCommand {
            get {
                if (__onOpenCommand == null) {
                    __onOpenCommand = new RelayCommand<object>((param) => OnOpen(param));
                }
                return __onOpenCommand;
            }
        }

        public RelayCommand<object> OnSaveCommand {
            get {
                if (__onSaveCommand == null) {
                    __onSaveCommand = new RelayCommand<object>((param) => OnSave(param));
                }
                return __onSaveCommand;
            }
        }

        public MainViewModel() {
            ConnectinoStringLst = new List<ConnectionStringModel>();
        }

        private void OnClose(object param) {
            Application.Current.MainWindow.Close();
        }

        private void OnOpen(object param) {
            OpenFileDialog _openFileDialog = new OpenFileDialog() {
                DefaultExt = ".xml",
                Filter = "eXtensible Markup Language file (*.xml)|*.xml",
                Multiselect = false,
            };

            if (_openFileDialog.ShowDialog() == true) {
                ConnectinoStringLst = Utils.GetConnectionStringList(_openFileDialog.FileName);
                ConnectinoStringLst.Select(q => q.wConnectionString = __symCrpt.Decrypt(q.wConnectionString)).ToList();
            }
        }

        private void OnSave(object param) {
            ConnectinoStringLst = ConnectinoStringLst.Where(q => !string.IsNullOrEmpty(q.wIPAddress) && !string.IsNullOrEmpty(q.wConnectionString)).ToList();

            if (ConnectinoStringLst != null && ConnectinoStringLst.Count() > 0) {
                ConnectinoStringLst.Select(q => q.wConnectionString = __symCrpt.Encrypt(q.wConnectionString)).ToList();
                SaveFileDialog _saveFileDialog = new SaveFileDialog() {
                    DefaultExt = ".xml",
                    FileName = "connectionString.xml",
                    Filter = "eXtensible Markup Language file (*.xml)|*.xml"
                };

                if (_saveFileDialog.ShowDialog() == true) {
                    Utils.SetConnectionString(ConnectinoStringLst, _saveFileDialog.FileName);
                    ConnectinoStringLst.Select(q => q.wConnectionString = __symCrpt.Decrypt(q.wConnectionString)).ToList();
                }
            }
        }
    }
}