using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Others.OthersService;
using RollsMary.Others.Service;
using RollsMary.Others.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Others.ViewModel {
    /// <summary>
    /// 會計 > 目標轉碼數
    /// </summary>
    public class TargetRollingLstViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TargetRollingLstViewModel>(TypeKey);
        }

        #region private properties
        private IOthersRepository _repository;
        #endregion private properties

        #region Constructor
        public TargetRollingLstViewModel(IOthersRepository pRepository) {
            _repository = pRepository;
        }
        #endregion Constructor

        #region getters and setters

        //private string _wYearMth;
        //public string wYearMth
        //{
        //    get
        //    {
        //        if (_wYearMth == null)
        //            _wYearMth = "";
        //        return _wYearMth;
        //    }
        //    set { Set(() => wYearMth, ref _wYearMth, value); }
        //}


        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.CheckBox1,
                        pSeq = 1,
                        pVisibility = true,
                        pCheckBox_Text = Lang.wChkFilter
                    });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Date,
                        pSeq = 2,
                        pVisibility = true,
                        pDateIsShowDate = false,
                        pDateIsShowYear = false,
                        pDateIsShowYearMth = true,
                        pDate_YearMthText = Lang.wYearMth,

                    });


                }
                return _spvm;
            }
        }

        private ObservableCollection<GetTargetRollingResult> _GetRollingYearMthResult;
        public ObservableCollection<GetTargetRollingResult> GetRollingYearMthResult {
            get {
                if (_GetRollingYearMthResult == null)
                    _GetRollingYearMthResult = new ObservableCollection<OthersService.GetTargetRollingResult>();
                return _GetRollingYearMthResult;
            }
            set { Set(() => GetRollingYearMthResult, ref _GetRollingYearMthResult, value); }
        }


        private DataList<GetTargetRollingResult> _GetTargetRollingResult;

        public DataList<GetTargetRollingResult> GetTargetRollingResult {
            get {
                if (_GetTargetRollingResult == null)
                    _GetTargetRollingResult = new DataList<GetTargetRollingResult>();
                return _GetTargetRollingResult;
            }
            set { Set(() => GetTargetRollingResult, ref _GetTargetRollingResult, value); }
        }

        private string _wYearMth;
        public string wYearMth {
            get {
                if (_wYearMth == null)
                    _wYearMth = string.Empty;
                return _wYearMth;
            }
            set {
                Set(() => wYearMth, ref _wYearMth, value);
            }
        }


        private int _wRecordCount;
        public int wRecordCount { get { return _wRecordCount; } set { Set(() => wRecordCount, ref _wRecordCount, value); } }
        #endregion getters and setters

        #region Command
        //Grid Command

        public override void Run_AddCommand() {
            Check_ActionCodeProcess("INSERT", new ModelBase {
                bFunctionCd = "TARGETROLLINGLST",
                bActionType = ActionType.INSERT,
                bData = new GetTargetRollingResult { wYearMth = "", wCompNo = 0, wCageCodeIn = "", wStatus = 'A', wTargetAmt = 0 }
            },
                "TARGETROLLINGLST");
            //GetTargetRollingResult = new DataList<SetTargetRollingResult>();


            //ModelBase _param = new ModelBase() { bFunctionCd = "TARGETROLLINGDTL", bActionType = ActionType.INSERT, bData = new GetTargetRollingResult { wYearMth = "", wCompNo = 0, wStatus = 'A', wTargetAmt = 0 } };
            GetTargetRollingResult = new DataList<GetTargetRollingResult>();
            // CreatePageTargetRollingDtl(_param);
            base.Run_AddCommand();
        }

        private void CreatePageTargetRollingDtl(ModelBase pParam) {
            CreatePage(typeof(TargetRollingDtlView).Module.Name, typeof(TargetRollingDtlView).FullName,
                ViewModelCode.TARGETROLLINGDTL, pParam, pParam.bActionType);
        }

        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return _editGrid;
            }
        }



        private ICommand __selectionChangedCommand;
        public ICommand SelectionChangedCommand {
            get {
                if (__selectionChangedCommand == null) {
                    __selectionChangedCommand = new RelayCommand<GetTargetRollingResult>((param) => SelectionChanged(param));
                }
                return __selectionChangedCommand;
            }
        }


        #endregion Command

        #region public function
        public override void Run_SearchCommand() {
            LoadRollingYearMthData();
            base.Run_SearchCommand();
        }


        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.TARGETROLLINGLST;
            TitleName = Lang.typeTARGETROLLINGLST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, true, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);
            LoadRollingYearMthData();
            base.Preload();
        }
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pActionType.Equals("INSERT") || pActionType.Equals("UPDATE"))
                //CreatePage("RollsMary.Others.dll", "RollsMary.Others.View.TargetRollingDtlView", pFunctionCd, pParam, pParam.bActionType);
                CreatePage(typeof(TargetRollingDtlView).Module.Name, typeof(TargetRollingDtlView).FullName,
                    ViewModelCode.TARGETROLLINGDTL, pParam, pParam.bActionType);
            base.px_ProcessAction(pFunctionCd, pActionType, pParam);
        }

        #endregion public function

        #region private Function

        private void SelectionChanged(GetTargetRollingResult param) {
            if (param != null)
                LoadTargetRollingData(param.wYearMth);
        }

        private void LoadRollingYearMthData() {
            try {
                GetTargetRollingRp _rp = _repository.GetTargetRolling(
                    new GetTargetRollingRt {
                        pYearMth = (_spvm.wCheckBox1 ?? "").FirstOrDefault() == 'Y' ? _spvm.UcDateVM.wYearMth : ""
                    });
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        GetRollingYearMthResult = new ObservableCollection<GetTargetRollingResult>(_rp.wLst.GroupBy(x => x.wYearMth).Select(x => new GetTargetRollingResult { wYearMth = x.First().wYearMth }).OrderBy(x => x.wYearMth));
                    } else {
                        if (GetRollingYearMthResult != null) {
                            GetRollingYearMthResult.Clear();
                        }
                    }
                    wRecordCount = (GetRollingYearMthResult == null) ? 0 : GetRollingYearMthResult.Count();
                    if (wRecordCount == 0) {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    wRecordCount = 0;
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }

            } catch (Exception _ex) {
                wRecordCount = 0;
                throw _ex;
            }
        }

        private void LoadTargetRollingData(string wYearMth) {
            try {
                GetTargetRollingRp _rp = _repository.GetTargetRolling(
                    new GetTargetRollingRt {
                        pYearMth = wYearMth
                    });
                GetTargetRollingResult.Clear();

                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        List<GetTargetRollingResult> _list = new List<OthersService.GetTargetRollingResult>();
                        foreach (GetTargetRollingResult _result in _rp.wLst)
                            GetTargetRollingResult.Add(new GetTargetRollingResult {
                                wCompNo = _result.wCompNo,
                                wCageCodeIn = _result.wCageCodeIn,
                                wStatus = _result.wStatus,
                                wTargetAmt = _result.wTargetAmt,
                                wUpdBy = _result.wUpdBy,
                                wUpdDt = _result.wUpdDt,
                                wYearMth = _result.wYearMth,
                                RowID = _result.RowID,
                                RecordState = "U"

                            });
                    } else {
                        if (GetTargetRollingResult != null) {
                            GetTargetRollingResult.Clear();
                        }
                    }
                    wRecordCount = (GetTargetRollingResult == null) ? 0 : GetTargetRollingResult.Count();
                    if (wRecordCount == 0) {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    wRecordCount = 0;
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }

            } catch (Exception _ex) {
                wRecordCount = 0;
                throw _ex;
            } finally {
            }
        }


        private void EditData(object param) {
            //Check_ActionCodeProcess("UPDATE", new ModelBase { bFunctionCd = "TARGETROLLINGDTL", bActionType = ActionType.UPDATE, bData = param as GetTargetRollingResult }, "TARGETROLLINGDTL");
            //GetTargetRollingResult = new DataList<SetTargetRollingResult>();

            ModelBase _param = new ModelBase() { bFunctionCd = "TARGETROLLINGDTL", bActionType = ActionType.UPDATE, bData = param as GetTargetRollingResult };
            GetTargetRollingResult = new DataList<GetTargetRollingResult>();
            CreatePageTargetRollingDtl(_param);
        }



        #endregion private Function
    }
}
