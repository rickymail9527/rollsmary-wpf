using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Base.ViewModel.UserControls {

    public class UcWeekSumScheduleViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcWeekSumScheduleViewModel>(TypeKey);
        }

        public Service.BaseRepository __repository = new Service.BaseRepository();

        public UcWeekSumScheduleViewModel() {
            PopupReturnRegisterMessage();
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCWEEKSUMSCHEDULE;
            ModuleTitle = "Uc UcWeekSumSchedule";

        }


        #region get and setter
        private ObservableCollection<WeekScheduleModel> _AllWeekScheduleLst;
        public ObservableCollection<WeekScheduleModel> AllWeekScheduleLst {
            get { return _AllWeekScheduleLst; }
            set { Set(() => AllWeekScheduleLst, ref _AllWeekScheduleLst, value); }
        }

        private List<GetCalendarInfoListResult> _ScheduleLst;
        public List<GetCalendarInfoListResult> ScheduleLst {
            get { return _ScheduleLst; }
            set { Set(() => ScheduleLst, ref _ScheduleLst, value); }
        }

        private Dictionary<string, List<GetCalendarInfoListResult>> _DicScheduleLst;
        public Dictionary<string, List<GetCalendarInfoListResult>> DicScheduleLst {
            get { return _DicScheduleLst; }
            set { Set(() => DicScheduleLst, ref _DicScheduleLst, value); }
        }

        private DateTime _StartTime = DateTime.Now;
        public DateTime StartTime {
            get { return _StartTime; }
            set {
                Set(() => StartTime, ref _StartTime, value);
                if (StartTime != null) {
                    LoadScheduleLst();
                }
            }
        }

        private string _wAgentCodeIn;
        public string wAgentCodeIn {
            get { return _wAgentCodeIn; }
            set { Set(() => wAgentCodeIn, ref _wAgentCodeIn, value); }
        }

        private string _wTitle;
        public string wTitle {
            get { return _wTitle; }
            set { Set(() => wTitle, ref _wTitle, value); }
        }


        #endregion

        #region RelayCommand
        #endregion

        private async void LoadScheduleLst() {
            DateTime _dateBegin = new DateTime();
            DateTime _dateEnd = new DateTime();
            Utils.GetCalendarWeekDate(StartTime, ref _dateBegin, ref _dateEnd);

            wTitle = _dateBegin.ToString("D") + " - " + _dateEnd.ToString("M");

            List<WeekScheduleModel> _modelList = new List<WeekScheduleModel>();
            for (int i = 0; i < 7; i++) {
                DateTime _dt = _dateBegin.AddDays(i);
                WeekScheduleModel _model = new WeekScheduleModel();
                _model.UcDaySumScheduleVM = new UcDaySumScheduleViewModel();
                _model.UcDaySumScheduleVM.Date = _dt;
                _modelList.Add(_model);
            }

            GetCalendarInfoListRt _rt = new GetCalendarInfoListRt() { pAgentCodeIn = wAgentCodeIn, pFromDate = _dateBegin, pToDate = _dateEnd, bUserLineGrp = LoginInfo.wLineGrp };
            GetCalendarInfoListRp _rp = await __repository.GetCalendarInfoList(_rt);
            if (_rp.msg == "OK") {
                if (_rp.wLst != null && _rp.wLst.Count() > 0) {
                    ScheduleLst = new List<GetCalendarInfoListResult>(_rp.wLst);
                    List<GetCalendarInfoListResult> _list = ScheduleLst.Where(r => r.wStartTime.ToShortDateString() != r.wEndTime.ToShortDateString()).ToList();

                    foreach (GetCalendarInfoListResult item in _list) {
                        int _count = (item.wEndTime - item.wStartTime).Days;
                        DateTime _dt = item.wStartTime;
                        for (int i = 1; i <= _count; i++) {
                            GetCalendarInfoListResult _result = new GetCalendarInfoListResult() {
                                RowID = item.RowID,
                                wAgentCodeIn = item.wAgentCodeIn,
                                wAgentCName = item.wAgentCName,
                                wAgentCode_Display = item.wAgentCode_Display,
                                wDate = item.wDate,
                                wEndTime = item.wEndTime,
                                wLocation = item.wLocation,
                                wReferRid = item.wReferRid,
                                wRemark = item.wRemark,
                                wStartTime = _dt.AddDays(i),
                                wTitle = item.wTitle,
                                wType = item.wType,
                                wUpdby = item.wUpdby,
                                wUpdDt = item.wUpdDt
                            };
                            ScheduleLst.Add(_result);
                        }
                    }
                    List<string> dtList = ScheduleLst.GroupBy(g => g.wStartTime).Select(s => s.Key.ToShortDateString()).ToList();
                    DicScheduleLst = new Dictionary<string, List<GetCalendarInfoListResult>>();
                    foreach (string item in dtList.OrderBy(o => o).Distinct().ToList()) {
                        if (DicScheduleLst.ContainsKey(item)) {
                            DicScheduleLst[item].AddRange(ScheduleLst.Where(s => s.wStartTime.ToShortDateString() == item).ToList());
                        } else {
                            DicScheduleLst.Add(item, ScheduleLst.Where(s => s.wStartTime.ToShortDateString() == item).ToList());
                        }
                    }

                    foreach (var item in DicScheduleLst) {
                        List<GetCalendarInfoListResult> _dataList = item.Value;
                        DateTime dt = _dataList.Select(s => s.wStartTime).FirstOrDefault();
                        WeekScheduleModel _model = _modelList.Where(r => r.UcDaySumScheduleVM.Date.ToShortDateString() == dt.ToShortDateString()).FirstOrDefault();
                        if (_model != null) {
                            _model.UcDaySumScheduleVM.Count = _dataList.Count;
                            _model.UcDaySumScheduleVM.ScheduleLst = new ObservableCollection<GetCalendarInfoListResult>(_dataList);

                        }
                    }
                }
            } else {
                ShowMessage(DialogType.Information, Lang.global_msgError + _rp.msg);
            }
            AllWeekScheduleLst = new ObservableCollection<WeekScheduleModel>(_modelList);
        }

        private void PopupReturnRegisterMessage() {
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<PopupScheduleInfoMessage>(this, OnLoadData);
            GalaSoft.MvvmLight.Messaging.Messenger.Default.Register<PopupScheduleInfoMessage>(this, OnLoadData);
        }

        private void OnLoadData(PopupScheduleInfoMessage meaage) {
            LoadScheduleLst();
        }



    }
}