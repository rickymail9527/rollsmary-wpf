using RollsMary.Base.BaseService;
using RollsMary.BPlay.Model.Message;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.BPlay.ViewModel.Popup {
    public class PrintPreviewConfirmSheetViewModel : RollsMary.Base.ViewModel.ViewModelPrintoutBase<PrintPreviewConfirmSheetMessage> {
        public PrintPreviewConfirmSheetViewModel() {
        }
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.PRINTPRIVIEWCONFIRM;
            ModuleTitle = "Hotel Room Printview";

            base.TitleName = Lang.PrintPreview;
            base.Set_ViewModel();
        }

        protected override async void LoadData() {
            base.LoadData();
            _printObj.sPrintDate = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATEMINUTE);
            if (_printObj.wSettleDateTime != null) {
                _printObj.sSettleDate = ((DateTime)_printObj.wSettleDateTime).ToString(ConstantString.STR_DATE);

                _printObj.sSettleTime = ((DateTime)_printObj.wSettleDateTime).ToString(ConstantString.STR_DATE_HOURMIN);
            }

            _printObj.sRolling = Covert10KStr(_printObj.wRolling??0) + Lang.tenk;
            _printObj.sCommission = Covert10KStr(_printObj.wCapitalCommission ?? 0) + Lang.tenk;
            _printObj.sTableCheckOutAmt = Covert10KStr(_printObj.wTableCheckOutAmt ?? 0) + Lang.tenk;

            if (_printObj.wWinLoss + _printObj.wTips >= 0) {
                //客上數
                _printObj.sCustWin = Covert10KStr(Math.Abs((decimal)(_printObj.wWinLoss ?? 0) + _printObj.wTips)) + Lang.tenk;
                _printObj.sAgentLoss = Covert10KStr(Math.Abs((decimal)(_printObj.wCapitalWinLoss ?? 0))) + Lang.tenk;
                _printObj.sRealLoss = Covert10KStr(Math.Abs((decimal)(_printObj.wCapitalRealWinLoss??0))) + Lang.tenk;

            }
            else {
                //客下數
                _printObj.sCustLoss = Covert10KStr(Math.Abs((decimal)(_printObj.wWinLoss??0) + _printObj.wTips)) + Lang.tenk;
                _printObj.sAgentWin = Covert10KStr(Math.Abs((decimal)(_printObj.wCapitalWinLoss??0))) + Lang.tenk;
                _printObj.sRealWin = Covert10KStr(Math.Abs((decimal)(_printObj.wCapitalRealWinLoss??0))) + Lang.tenk;
            }

            _printObj.sCashOut = "";
            _printObj.sTips = _printObj.wTipsStr;

            RaisePropertyChanged("Msg");
        }

        private string Covert10KStr(object value) {

            if (value == null) return "";
            try {
                if (value is decimal) {
                    return ((decimal)value / 10000).ToString(ConstantString.STR_AMT_FORMAT);
                }
                else
                    return ((double)value / 10000.0).ToString(ConstantString.STR_AMT_FORMAT);
            }
            catch { return ""; }
        }

        private PrintoutAlignTypesRt GetField(string field, int fontSize) {
            var item = new PrintoutAlignTypesRt() {
                FontSize = fontSize,
                RowId = -1,
                Left = 10,
                wTableName = "PrintPreviewConfirmSheet",
                Top = 10,
                wCompGroupID = LoginInfo.wCompGroupID ?? string.Empty,
                wCompNo = LoginInfo.wCompNo,
                wCageCodeIn = LoginInfo.wCageCodeIn,
                wConverter = string.Empty,
                wConverterParam = string.Empty,
                wFieldName = field,
                wHeight = null,
                wIsHeader = null,
                wLineGrp = string.Empty,
                wStringFormat = string.Empty,
                wWidth = null,
                key = field
            };

            return item;
        }

        protected override void InitEleStyleDefault() {
            base.InitEleStyleDefault();
            var _dic = new Dictionary<string, PrintoutAlignTypesRt>();
            _dic.Add("wPrintDate", GetField("wPrintDate", 18));
            _dic.Add("wSettleDateTime1", GetField("wSettleDateTime1", 18));
            _dic.Add("wSettleDateTime2", GetField("wSettleDateTime2", 18));
            _dic.Add("wRolling", GetField("wRolling", 18));
            _dic.Add("wCapitalCommission", GetField("wCapitalCommission", 18));
            _dic.Add("wTableCheckOutAmt", GetField("wTableCheckOutAmt", 18));
            _dic.Add("wCustWin", GetField("wCustWin", 18));
            _dic.Add("wAgentLoss", GetField("wAgentLoss", 18));
            _dic.Add("wRealLoss", GetField("wRealLoss", 18));
            _dic.Add("wCustLoss", GetField("wCustLoss", 18));
            _dic.Add("wAgentWin", GetField("wAgentWin", 18));
            _dic.Add("wRealWin", GetField("wRealWin", 18));
            _dic.Add("wTipsStr", GetField("wTipsStr", 18));
            _dic.Add("wRemark", GetField("wRemark", 18));
            EleStyle = _dic;
        }
    }
}
