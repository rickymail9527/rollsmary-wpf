using RollsMary.Share.Global;
using System;
using System.Drawing;
using System.Linq;
using System.Windows.Media.Imaging;

namespace RollsMary.Base.Model {

    public class DragDropModelBase : GalaSoft.MvvmLight.ViewModelBase {
        private string __recordState;

        public string RecordState {
            get { return __recordState; }
            set { Set(() => RecordState, ref __recordState, value); }
        }

        public long RowID { get; set; }

        public string wType { get; set; }

        private int __wLeft = 0;
        public int wLeft { get { return __wLeft; } set { Set(() => wLeft, ref __wLeft, value); } }

        private int __wTop = 0;
        public int wTop { get { return __wTop; } set { Set(() => wTop, ref __wTop, value); } }

        private double __wMultiplyValue = 1;

        public double wMultiplyValue {
            get { return __wMultiplyValue; }
            set { __wMultiplyValue = value; }
        }

        private bool __wIsNeedChangeSeatLoc = true;
        public bool wIsNeedChangeSeatLoc {
            get { return __wIsNeedChangeSeatLoc; }
            set { __wIsNeedChangeSeatLoc = value; }
        }

        private string __wTableCName;

        public string wTableCName {
            get { return __wTableCName; }
            set { Set(() => wTableCName, ref __wTableCName, value); }
        }

        private double __wSeatTextLeft = 0;
        public double wSeatTextLeft { get { return __wSeatTextLeft; } set { Set(() => wSeatTextLeft, ref __wSeatTextLeft, value); } }
        private double __wSeatTextTop = 0;
        public double wSeatTextTop { get { return __wSeatTextTop; } set { Set(() => wSeatTextTop, ref __wSeatTextTop, value); } }

        private double __wOutSeatTextLeft = 0;
        public double wOutSeatTextLeft { get { return __wOutSeatTextLeft; } set { Set(() => wOutSeatTextLeft, ref __wOutSeatTextLeft, value); } }
        private double __wOutSeatTextTop = 0;
        public double wOutSeatTextTop { get { return __wOutSeatTextTop; } set { Set(() => wOutSeatTextTop, ref __wOutSeatTextTop, value); } }

        //控制wSeatTextLeft,wSeatTextTop完成改變之後再change wTextLeft和wTextTop,不然會發生跳變
        private bool __wIsTextLocChanged;
        public bool wIsTextLocChanged { get { return __wIsTextLocChanged; } set { Set(() => wIsTextLocChanged, ref __wIsTextLocChanged, value); } }

        private string __wTextMovingWidth;
        public string wTextMovingWidth {
            get {
                __wTextMovingWidth = SysInfo.mSysTable.Where(w => w.wItemCode == "FLOORPLAN_SEATTEXT_MAX_MOVING_WITH").Select(g => g.wValue).FirstOrDefault() ?? "200";
                return __wTextMovingWidth;
            }
            set { __wTextMovingWidth = value; }
        }

        private string __wTextMovingHeight;
        public string wTextMovingHeight {
            get {
                __wTextMovingHeight = SysInfo.mSysTable.Where(w => w.wItemCode == "FLOORPLAN_SEATTEXT_MAX_MOVING_HEIGHT").Select(g => g.wValue).FirstOrDefault() ?? "200";
                return __wTextMovingHeight;
            }
            set { __wTextMovingHeight = value; }
        }
    

        private int __wWidth = 0;
        public int wWidth {
            get {
                if (!string.IsNullOrEmpty(wType)) {
                    BitmapImage _source = new BitmapImage(new Uri("pack://application:,,,/RollsMary.Share;Component/Resources/Images/" + wType + ".png"));

                    if (_source != null)
                        __wWidth = Convert.ToInt32(_source.PixelWidth);
                }

                return (int)(__wWidth * wMultiplyValue);
            }

            set { Set(() => wWidth, ref __wWidth, value); }
        }

        private int __wHeight = 0;

        public int wHeight {
            get {
                if (!string.IsNullOrEmpty(wType)) {
                    BitmapImage _source = new BitmapImage(new Uri("pack://application:,,,/RollsMary.Share;Component/Resources/Images/" + wType + ".png"));

                    if (_source != null)
                        __wHeight = Convert.ToInt32(_source.PixelHeight);
                }

                return (int)(__wHeight * wMultiplyValue);
            }

            set { Set(() => wHeight, ref __wHeight, value); }
        }

        private int __wRotation = 0;
        public int wRotation { get { return __wRotation; } set { Set(() => wRotation, ref __wRotation, value); RaisePropertyChanged("wDisplayRotation"); } }

        private int __wDeltaRotation = 0;
        public int wDeltaRotation { get { return __wDeltaRotation; } set { Set(() => wDeltaRotation, ref __wDeltaRotation, value); RaisePropertyChanged("wDisplayRotation"); } }

        public int wDisplayRotation {
            get {
                int _rtn = wRotation + wDeltaRotation;

                if (_rtn > 360)
                    _rtn -= 360;
                else if (_rtn < -360)
                    _rtn += 360;

                return _rtn;
            }
        }

        private bool __isSelected = false;

        public bool IsSelected {
            get { return __isSelected; }
            set { Set(() => IsSelected, ref __isSelected, value); }
        }

        private bool __isRotating = false;

        public bool IsRotating {
            get { return __isRotating; }
            set { Set(() => IsRotating, ref __isRotating, value); }
        }

        private bool __wShowDetails = false;

        public bool wShowDetails {
            get { return __wShowDetails; }
            set { Set(() => wShowDetails, ref __wShowDetails, value); }
        }

        public string wImagePath {
            get { return "/RollsMary.Share;Component/Resources/images/" + wType + ".png"; }
        }
    }
}