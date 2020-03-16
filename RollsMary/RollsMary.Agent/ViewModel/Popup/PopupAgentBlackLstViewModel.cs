using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Base.Model;
using RollsMary.Base.View.UserControls;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global.Constants;
using System.Collections.Generic;
using System.Windows.Input;
using System.Windows.Media.Imaging;

namespace RollsMary.Agent.ViewModel.Popup {
    public class PopupAgentBlackLstViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

        }
        private AgentRepository _repository = new AgentRepository();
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
            GetDocumentByCategoryTypeResult _rt = new GetDocumentByCategoryTypeResult();
            _rt = item.PhotoResult;
            CreatePopup(typeof(UcPhotoEnlargeView), "PhotoEnlarge", new UploadFileModel() {
                pIsSUNERPDB = true,
                wRefRID = _rt.wRefRID.ToString(),
                wDesc = _rt.wDesc,
                wFile = _rt.wDocName + _rt.wDocExt,
                RowID = _rt.RowID,
                wStatus = _rt.wStatus,
                wType = _rt.wType,
                wRefTable = _rt.wRefTable,
                wCategory = _rt.wCategory,
                wByteFile = _rt.wFileData.ToArray(),
                wFileExt = _rt.wDocExt,
                wFileName = _rt.wDocName,
                pPhotoGuid = _rt.wGuid,
                pAllByteFiles = null,
                wDocumentByCategoryTypeLst = null,
                pIsShowAddCommand = false,
                pIsShowDelCommand = false
            }, true, ActionType.EDIT);

        }

    }

    public class BlackListItem {
        public string Text { get; set; }
        public BitmapImage Photo { get; set; }
        public GetDocumentByCategoryTypeResult PhotoResult { get; set; }

        //private bool _VisPhoto = true;
        //public bool VisPhoto {
        //    get {
        //        _VisPhoto = !(Photo == null);
        //        return _VisPhoto;
        //    }
        //    set {
        //        _VisPhoto = value;
        //    }
        //}
    }
}
