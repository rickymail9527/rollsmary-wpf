using System;
using System.Globalization;
using System.Linq;
using System.Windows.Data;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Share.Helper.Converters {
    /// <summary>
    /// vwAgentRemarkHis 中的 cteLocationStr, 改為在client side用converter做顯示
    /// </summary>
    public class LocationCodeToTitleConverter : IValueConverter {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            /*View的Code:
               (SELECT      ',' + lu.wTitle
                        FROM      (SELECT wCode, wTitle FROM mLookUp WHERE wType='DEPT' and wUserLineGrp = arh.wUserLineGrp) AS lu
                        WHERE      ',' + arh.wLocation + ',' LIKE '%,' + lu.wCode + ',%'
                        FOR XML PATH('')), 1, 1, '') AS wLocationStr*/
            if (value == null) {
                return string.Empty;
            }
            string _titleStr = string.Empty;
            LocationCodeToTitleModel _model = Utils.CastWithPropertyNames<LocationCodeToTitleModel>(value);
            if (_model != null) {
                if (string.IsNullOrEmpty(_model.wLocation)) {
                    _titleStr = Lang.global_txtAll;
                }
                else {
                    var _lookupLst = SysInfo.mLookup.Where(x => x.wType == "DEPT" && x.wLang == SysInfo.LANGUAGE && (x.wUserLineGrp ?? string.Empty) == _model.wUserLineGrp).OrderBy(x => x.wSeqNo).Select(x => new Option() { Title = x.wTitle, Key = x.wCode }).ToList();
                    var _filter = _lookupLst.Where(s => (',' + _model.wLocation + ',').Contains("," + s.Key + ","));
                    foreach (var item in _filter) {
                        if (!string.IsNullOrEmpty(_titleStr)) {
                            _titleStr = _titleStr + ",";
                        }
                        _titleStr += item.Title;
                    }
                }

            }
            return _titleStr;

        }
        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            throw new NotImplementedException();
        }
    }
}
