using GalaSoft.MvvmLight.Command;
using RollsMary.Base.BaseService;
using RollsMary.Base.View.Popup;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System;
using System.Collections.ObjectModel;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Base.ViewModel.UserControls {

    public class UcDaySumScheduleViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcDaySumScheduleViewModel>(TypeKey);
        }


        public UcDaySumScheduleViewModel() {

        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCDAYSUMSCHEDULE;
            ModuleTitle = "Uc DaySumSchedule";
        }


        #region get and setter
        private ObservableCollection<GetCalendarInfoListResult> _ScheduleLst;
        public ObservableCollection<GetCalendarInfoListResult> ScheduleLst {
            get { return _ScheduleLst; }
            set { Set(() => ScheduleLst, ref _ScheduleLst, value); }
        }

        private Visibility _VisDaySumSchedule;
        public Visibility VisDaySumSchedule {
            get {
                return _VisDaySumSchedule;
            }
            set {
                Set(() => VisDaySumSchedule, ref _VisDaySumSchedule, value);
            }
        }

        private Visibility _VisScheduleLst;
        public Visibility VisScheduleLst {
            get {
                return _VisScheduleLst;
            }
            set {
                Set(() => VisScheduleLst, ref _VisScheduleLst, value);
            }
        }

        private bool _IsShowDaySumSchedule;
        public bool IsShowDaySumSchedule {
            get {
                return _IsShowDaySumSchedule;
            }
            set {
                Set(() => IsShowDaySumSchedule, ref _IsShowDaySumSchedule, value);
            }
        }

        private bool _IsShowEditButton = true;
        public bool IsShowEditButton {
            get {
                return _IsShowEditButton;
            }
            set {
                Set(() => IsShowEditButton, ref _IsShowEditButton, value);
            }
        }

        private DateTime _Date = DateTime.Now;
        public DateTime Date {
            get {
                return _Date;
            }
            set {
                Set(() => Date, ref _Date, value);
            }
        }

        //private DateTime _DayOfWeek;
        //public DateTime DayOfWeek {
        //    get {
        //        return _DayOfWeek;
        //    }
        //    set {
        //        Set(() => DayOfWeek, ref _DayOfWeek, value);
        //    }
        //}

        private int _Count;
        public int Count {
            get {
                return _Count;
            }
            set {
                Set(() => Count, ref _Count, value);
            }
        }


        #endregion

        #region RelayCommand

        private ICommand _ShowDtl_Command;
        public ICommand ShowDtl_Command {
            get {
                if (_ShowDtl_Command == null) {
                    _ShowDtl_Command = new RelayCommand<object>((param) => OnShowDtl(param as string));
                }
                return _ShowDtl_Command;
            }
        }

        private ICommand _EditGrid;
        public ICommand EditGrid {
            get {
                if (_EditGrid == null) {
                    _EditGrid = new RelayCommand<GetCalendarInfoListResult>((param) => OnEditGrid(param));
                }
                return _EditGrid;
            }
        }

        #endregion

        private void OnShowDtl(string DetailTitle) {
            switch (DetailTitle) {
                case "OPDAYSUM":
                    IsShowDaySumSchedule = !IsShowDaySumSchedule;
                    break;
            }
        }

        private void OnEditGrid(GetCalendarInfoListResult o) {
            CreatePopup(typeof(PopupScheduleInfoView), "UCSCHEDULEINFO_POPUP", new ModelBase() { bData = o, bFunctionCd = "UCSCHEDULEINFOVIEW_POPUP", bActionType = ActionType.UPDATE }, true, ActionType.INSERT);
        }

    }
}