using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Model;
using RollsMary.Agent.Service;
using RollsMary.Agent.View;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.IO;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel {
    /// <summary>
    /// 戶口資料 > 戶口備註
    /// </summary>
    public class AgentRecentRemarkHisViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AgentRecentRemarkHisViewModel>(TypeKey);
        }

        #region private properties
        private AgentRepository _repository = new AgentRepository();
        #endregion

        public AgentRecentRemarkHisViewModel() {

        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.AGENTRECENTREMARKHIS;
            ModuleTitle = Lang.typeAGENTRECENTREMARKHIS_Core;
            TitleName = Lang.typeAGENTRECENTREMARKHIS_Core;

            base.Set_ViewModel();
        }

        private ObservableCollection<GetAgentRemarkHis_ByUsrRIDResult> _agentRemarkResult;
        public ObservableCollection<GetAgentRemarkHis_ByUsrRIDResult> AgentRemarkResult {
            get { return _agentRemarkResult; }
            set { Set(() => AgentRemarkResult, ref _agentRemarkResult, value); }
        }

        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        public override void Run_SearchCommand() {
            //LoadData();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override void Preload() {
            if (LoginInfo.wUserId == "admin10")
                VisResizeBtn = Visibility.Visible;

            Run_Base_Command(CommandLst.SearchCommand);

            base.Preload();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetAgentRemarkHisResult>(pListView);
        //}

        //Grid Command
        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return _editGrid;
            }
        }

        #region Function
        private async void LoadData() {
            try {
                IsBusy = true;
                GetAgentRemarkHis_ByUsrRIDRt _rt = new GetAgentRemarkHis_ByUsrRIDRt { pUpdByRid = LoginInfo.wUserRid ?? 0, bPageNum = UcPagerVM.PageNum, bPageSize = UcPagerVM.PageSize };

                GetAgentRemarkHis_ByUsrRIDRp _rp = await _repository.GetAgentRemarkHis_ByUsrRIDAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.mLst.Any()) {
                        AgentRemarkResult = new ObservableCollection<GetAgentRemarkHis_ByUsrRIDResult>(_rp.mLst);
                        _UcPagerVM.RecordCount = AgentRemarkResult.Select(s => s.wCnt).FirstOrDefault() ?? 0;

                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (AgentRemarkResult != null)
                            AgentRemarkResult.Clear();

                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private void EditData(object pRecord) {
            Check_ActionCodeProcess("EDIT", new Base.Model.EditAgentRemarkHisMessage() { RowId = ((GetAgentRemarkHis_ByUsrRIDResult)pRecord).RowID, pActionType = 'U', bActionType = ActionType.EDIT }, ViewModelCode.AGENTREMARKHISLST);
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            // Core View
            CreatePageAgentRemarkHisDtl(pParam);
        }

        private void CreatePageAgentRemarkHisDtl(ModelBase pParam) {

            CreatePage(typeof(AgentRemarkHisDtlView).Module.Name, typeof(AgentRemarkHisDtlView).FullName, "AGENTREMARKHISDTL", pParam, pParam.bActionType);

        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    LoadData();
                    break;
            }
        }

        #endregion

        #region Resize Images
        private Visibility __VisResizeBtn = Visibility.Collapsed;

        public Visibility VisResizeBtn {
            get {
                return __VisResizeBtn;
            }
            set { Set(() => VisResizeBtn, ref __VisResizeBtn, value); }
        }

        private string __mydocpath = Environment.CurrentDirectory + "\\logs";

        private RelayCommand __ResizeImageCommand;

        public RelayCommand ResizeImageCommand {
            get {
                if (__ResizeImageCommand == null) {
                    __ResizeImageCommand = new RelayCommand(() => this.OnResizeImageCommand());
                }
                return __ResizeImageCommand;
            }
        }

        private RelayCommand __GenThumbnailCommand;

        public RelayCommand GenThumbnailCommand {
            get {
                if (__GenThumbnailCommand == null) {
                    __GenThumbnailCommand = new RelayCommand(() => this.OnGenThumbnailCommand());
                }
                return __GenThumbnailCommand;
            }
        }

        private List<string> _finishedImgID = new List<string>();
        private async void OnResizeImageCommand() {
            try {
                IsBusy = true;

                GetLargeSizeImagesRp _rp = await _repository.GetLargeSizeImages();
                Base.BaseService.GetDocumentByCategoryTypeRp rp = new Base.BaseService.GetDocumentByCategoryTypeRp();
                var _bRepository = new Base.Service.BaseRepository();
                if (_rp.msg == "OK") {
                    if (_rp.wLst.Any()) {
                        foreach (var _img in _rp.wLst) {
                            rp = await _bRepository.GetDocumentByCategoryTypeAsync(
                                new Base.BaseService.GetDocumentByCategoryTypeRt() {
                                    pRefRID = _img.wRefRID, pCategory = _img.wCategory, pType = _img.wType
                                });
                            SaveFile(_img, rp.wByteFileLst[0]);
                            RemoveFile(_img);
                            rp = null;
                        }
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception _ex) {

            } finally {
                var _filename = @"\ResizeImageLog_" + DateTime.Now.AddHours(8).Ticks + ".txt";

                using (StreamWriter outputFile = new StreamWriter(__mydocpath + _filename, true)) {
                    foreach (var _rowId in _finishedImgID) {
                        outputFile.WriteLine("'" + _rowId + "', ");
                    }
                }
                _finishedImgID = new List<string>();
                IsBusy = false;
            }
        }

        private async void OnGenThumbnailCommand() {
            try {
                IsBusy = true;

                GetImagesWithoutThumbRp _rp = await _repository.GetImagesWithoutThumbAsync();
                GetDocumentByIdRp rp = new GetDocumentByIdRp();
                if (_rp.msg != "OK") {
                    //if (_rp.wLst.Any()) {
                    //    await Task.Run(async () => {
                    //        foreach (var _img in _rp.wLst) {
                    //            rp = await _repository.GetDocumentByIdAsync(_img.RowID ?? 0);
                    //            GenThumbnails(rp.wRtn);
                    //            rp = null;
                    //        }
                    //    });

                    //} else {
                    //    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    //}
                    //} else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception _ex) {

            } finally {
                //    var _filename = @"\ResizeImageLog_" + DateTime.Now.AddHours(8).Ticks + ".txt";

                //    using (StreamWriter outputFile = new StreamWriter(__mydocpath + _filename, true)) {
                //        foreach (var _rowId in _finishedImgID) {
                //            outputFile.WriteLine("'" + _rowId + "', ");
                //        }
                //    }
                //    _finishedImgID = new List<string>();
                IsBusy = false;
            }
        }

        //private byte[] ResizeImage(byte[] imageByte) {

        //    var _image = new BitmapImage();
        //    using (var _ms = new MemoryStream(imageByte)) {
        //        _image.BeginInit();
        //        _image.CacheOption = BitmapCacheOption.OnLoad; // here
        //        _image.StreamSource = _ms;
        //        _image.EndInit();
        //    }
        //    imageByte = null;

        //    int _longSide = Math.Max(_image.PixelHeight, _image.PixelWidth);
        //    double _ratio = (_longSide >= ConstantString.IMAGERESOLUTION) ? (ConstantString.IMAGERESOLUTION / _longSide) : 1;
        //    _image.DecodePixelHeight = (int)(_image.PixelHeight * _ratio);
        //    _image.DecodePixelWidth = (int)(_image.PixelWidth * _ratio);
        //    //wPhoto.EndInit();

        //    JpegBitmapEncoder encoder = new JpegBitmapEncoder();
        //    encoder.Frames.Add(BitmapFrame.Create(_image));
        //    using (MemoryStream ms = new MemoryStream()) {
        //        encoder.Save(ms);
        //        return ms.ToArray();
        //    }
        //}

        private async void SaveFile(GetLargeSizeImagesResult toResize, byte[] imgToResize) {
            List<GetDocumentResult> photoLst = new List<GetDocumentResult>();
            photoLst.Add(new GetDocumentResult() {
                RowID = 0,
                wCageCodeIn = toResize.wCageCodeIn,
                wCompNo = toResize.wCompNo,
                wRefTable = toResize.wRefTable,
                wRefRID = Convert.ToInt64(toResize.wRefRID),
                wStatus = toResize.wStatus,
                wType = toResize.wType,
                wUpdDt = toResize.wUpdDt,
                wCategory = toResize.wCategory,
                wDesc = toResize.wDesc,
                wDocExt = toResize.wDocExt,
                wDocName = toResize.wDocName,
                wUpdBy = toResize.wUpdBy,
                wSysRemark = toResize.wSysRemark
            });
            SetDocument_AgentRp _rtn = new SetDocument_AgentRp();
            SetDocument_AgentRt rt = new SetDocument_AgentRt() {
                //bActionType = PageActionType == ActionType.INSERT ? 'I' : PageActionType == ActionType.EDIT ? 'U' : 'D',
                bActionType = 'I',
                pDocumentModel = photoLst.ToArray(),
                pByteFile = imgToResize,
                bMainCompNo = LoginInfo.wCompMainNo
            };
            /* Add to list before start async task to make sure the ID can write to file */
            _finishedImgID.Add(toResize.RowID.ToString());
            _rtn = await _repository.SetDocumentAsync(rt);
            if (_rtn.ErrCode == 0) {
                ShowMessage(DialogType.Information, toResize.RowID.ToString() + "\n" + Lang.global_msgSuccess);
            } else {
                /* remove if the async task is fail */
                _finishedImgID.Remove(toResize.RowID.ToString());
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            }
            rt = null;
        }

        private async void GenThumbnails(GetDocumentByIdResult rtn) {
            try {
                var _guid = Func.GenGuid("DOC");

                rtn.wGuid = _guid;

                var _orgImg = rtn.CastWithPropertyNames<GetDocumentResult>();
                var _medImg = rtn.CastWithPropertyNames<GetDocumentResult>();
                var _smlImg = rtn.CastWithPropertyNames<GetDocumentResult>();

                List<GetDocumentResult> photoLst = new List<GetDocumentResult>();
                photoLst.Add(_orgImg);

                SetDocument_AgentRp orgRtn = new SetDocument_AgentRp();
                SetDocument_AgentRt orgRt = new SetDocument_AgentRt() {
                    //bActionType = PageActionType == ActionType.INSERT ? 'I' : PageActionType == ActionType.EDIT ? 'U' : 'D',
                    bActionType = 'U',
                    pDocumentModel = photoLst.ToArray(),
                    pByteFile = rtn.wFileData.ToArray(),
                    bMainCompNo = LoginInfo.wCompMainNo
                };

                _medImg.RowID = 0;
                _medImg.wSizeType = 'M';
                _medImg.wFileDataStreamID = null;

                List<GetDocumentResult> medLst = new List<GetDocumentResult>();
                medLst.Add(_medImg);

                SetDocument_AgentRp medRtn = new SetDocument_AgentRp();
                SetDocument_AgentRt medRt = new SetDocument_AgentRt() {
                    //bActionType = PageActionType == ActionType.INSERT ? 'I' : PageActionType == ActionType.EDIT ? 'U' : 'D',
                    bActionType = 'I',
                    pDocumentModel = medLst.ToArray(),
                    pByteFile = _medImg.wFileData.ToArray(),
                    bMainCompNo = LoginInfo.wCompMainNo
                };

                _smlImg.RowID = 0;
                _smlImg.wSizeType = 'S';
                _smlImg.wFileDataStreamID = null;

                List<GetDocumentResult> smlLst = new List<GetDocumentResult>();
                smlLst.Add(_smlImg);

                SetDocument_AgentRp smlRtn = new SetDocument_AgentRp();
                SetDocument_AgentRt smlRt = new SetDocument_AgentRt() {
                    //bActionType = PageActionType == ActionType.INSERT ? 'I' : PageActionType == ActionType.EDIT ? 'U' : 'D',
                    bActionType = 'I',
                    pDocumentModel = smlLst.ToArray(),
                    pByteFile = _smlImg.wFileData.ToArray(),
                    bMainCompNo = LoginInfo.wCompMainNo
                };

                /* Add to list before start async task to make sure the ID can write to file */
                _finishedImgID.Add(rtn.RowID.ToString());

                var _org = _repository.SetDocumentAsync(orgRt);
                var _med = _repository.SetDocumentTmpAsync(medRt, 750.0);
                var _sml = _repository.SetDocumentTmpAsync(smlRt, 75.0);

                var rptLst = await Task.WhenAll(_org, _med, _sml);

                if (rptLst[0].ErrCode == 0 && rptLst[1].ErrCode == 0 && rptLst[2].ErrCode == 0) {
                    ShowMessage(DialogType.Information, rtn.RowID.ToString() + "\n" + Lang.global_msgSuccess);
                } else {
                    /* remove if the async task is fail */
                    _finishedImgID.Remove(rtn.RowID.ToString());
                    ShowMessage(DialogType.Error, rtn.RowID.ToString() + "\n" + Lang.global_msgFail + "\n" + rptLst[0].msg + "\n" + rptLst[1].msg + "\n" + rptLst[2].msg);
                }

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, rtn.RowID.ToString() + "\n" + Lang.global_msgError + "\n" + _ex.Message);
            }
        }

        private async void RemoveFile(GetLargeSizeImagesResult toRemove) {
            SetDocument_AgentRp _rtn = new SetDocument_AgentRp();

            _rtn = await _repository.SetDocumentAsync(new SetDocument_AgentRt() {
                pDocumentModel = new GetDocumentResult[] { new GetDocumentResult() { RowID = toRemove.RowID, wStatus = toRemove.wStatus } },
                bActionType = 'D',
                bMainCompNo = LoginInfo.wCompMainNo
            });
            if (_rtn.ErrCode == 0) {
                //ShowMessage(DialogType.Information, Lang.global_msgSuccess);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            }
        }
        #endregion


    }
}
