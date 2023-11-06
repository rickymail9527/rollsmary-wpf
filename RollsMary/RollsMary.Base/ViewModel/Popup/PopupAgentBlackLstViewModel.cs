using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.Model;
using RollsMary.Base.Service;
using RollsMary.Base.View.Popup;
using RollsMary.Base.View.UserControls;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.IO;
using System.Threading;
using System.Windows.Input;
using System.Windows.Media.Imaging;
using System.Windows.Threading;

namespace RollsMary.Base.ViewModel.Popup {
    public class PopupAgentBlackLstViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

        }

        private BaseRepository _repository = new BaseRepository();
        private string _title_;
        public string Title {
            get { return _title_; }
            set {
                Set(() => Title, ref _title_, value);
            }
        }


        private List<BlackListItem> _agentBlackList_;
        public List<BlackListItem> AgentBlackList {
            get { return _agentBlackList_; }
            set {
                Set(() => AgentBlackList, ref _agentBlackList_, value);
            }
        }

        private bool _IsDisplayRemarkTitle;
        public bool IsDisplayRemarkTitle { get { return _IsDisplayRemarkTitle; } set { Set(() => IsDisplayRemarkTitle, ref _IsDisplayRemarkTitle, value); } }


        private ICommand _photoClickCommand;
        public ICommand PhotoClickCommand {
            get {
                if (_photoClickCommand == null) {
                    _photoClickCommand = new RelayCommand<BlackListItem>((param) => this.OnPhotoClickCommand(param));
                }
                return _photoClickCommand;
            }
        }

        public ICommand CloseCommand {
            get {
                return new RelayCommand<string>(OnCloseCommand);
            }
        }

        private void OnCloseCommand(string result) {
            //base.Run_CloseCommand(true);
            this.ParentWindow.DialogResult = (result == "OK");
            this.ParentWindow.Close();
        }

        private void OnPhotoClickCommand(BlackListItem item) {
            //GetDocumentByCategoryTypeResult _rt = new GetDocumentByCategoryTypeResult();
            //_rt = item.PhotoResult;
            CreatePopup(typeof(UcPhotoEnlargeView), "PhotoEnlarge", new UploadFileModel() {
                pIsSUNERPDB = true,
                //wRefRID = _rt.wRefRID.ToString(),
                //wDesc = _rt.wDesc,
                //wFile = _rt.wDocName + _rt.wDocExt,
                //RowID = _rt.RowID,
                //wStatus = _rt.wStatus,
                //wType = _rt.wType,
                //wRefTable = _rt.wRefTable,
                //wCategory = _rt.wCategory,
                //wByteFile = _rt.wFileData.ToArray(),
                //wFileExt = _rt.wDocExt,
                //wFileName = _rt.wDocName,
                pPhotoGuid = item.PhotoGuid,
                pAllByteFiles = null,
                wDocumentByCategoryTypeLst = null,
                pIsShowAddCommand = false,
                pIsShowDelCommand = false
            }, true, ActionType.EDIT);

        }

    }

    public class BlackListItem {
        public long? BlackListRID { get; set; }
        public string BlackListName { get; set; }
        public string BlackListType { get; set; }
        public string BlackListCompName { get; set; }
        public DateTime? BirthDate { get; set; }
        public string IDNo { get; set; }
        public string IDTypeName { get; set; }
        public string IsMatchBirthDate { get; set; }
        public string IsMatchIDNo { get; set; }
        public string IsMatchName { get; set; }
        public string Remark { get; set; }
        public string RemarkTitle { get; set; }        //OP#40521, [黑名單] 黑名單優化 2021-02-03
        public bool IsDisplayRemarkTitle { get; set; } //OP#40521, [黑名單] 黑名單優化 2021-02-03
        public BitmapImage Photo { get; set; }
        public byte[] PhotoByte { get; set; }
        public string PhotoGuid { get; set; }

        private bool _VisPhoto = true;
        public bool VisPhoto {
            get {
                _VisPhoto = !(Photo == null);
                return _VisPhoto;
            }
            set {
                _VisPhoto = value;
            }
        }
    }

    public class PopupBlackLstViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupBlackLstViewModel>(TypeKey);
        }
        public PopupBlackLstViewModel() {
            Messenger.Default.Register<BlackLstMessage>(this, message => {
                //PopupAgentBlackLstView pav = new PopupAgentBlackLstView(new PopupAgentBlackLstViewModel() {
                //    Title = message.Title,
                //    AgentBlackList = message.BlackList
                //});
                //((PopupAgentBlackLstViewModel)pav.DataContext).ParentWindow = pav;
                //pav.ShowDialog();
                if (Thread.CurrentThread == Dispatcher.CurrentDispatcher.Thread) {
                    System.Windows.Application.Current.Dispatcher.BeginInvoke(DispatcherPriority.Normal, (ThreadStart)delegate () {
                        OnDialogMessage(message);
                    });
                } else {
                    OnDialogMessage(message);
                }
            });
        }

        public void OnDialogMessage(BlackLstMessage msg) {
            foreach (var item in msg.BlackList) {
                BitmapImage _image = null;
                if (item.PhotoByte != null) {
                    using (var _ms = new MemoryStream(item.PhotoByte)) {
                        _image = new BitmapImage();
                        _image.BeginInit();
                        _image.CacheOption = BitmapCacheOption.OnLoad;
                        _image.StreamSource = _ms;
                        _image.EndInit();
                    }
                }
                item.Photo = _image;
            }
            PopupAgentBlackLstView pav = new PopupAgentBlackLstView(new PopupAgentBlackLstViewModel() {
                Title = msg.Title,
                AgentBlackList = msg.BlackList
            });
            ((PopupAgentBlackLstViewModel)pav.DataContext).ParentWindow = pav;
            pav.ShowDialog();
        }
    }
}
