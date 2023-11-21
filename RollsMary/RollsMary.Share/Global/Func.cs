using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Models.SMS;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Drawing.Imaging;
using System.Globalization;
using System.IO;
using System.IO.Pipes;
using System.Linq;
using System.Reflection;
using System.Reflection.Emit;
using System.Text.RegularExpressions;
using System.Threading;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using System.Windows.Threading;
using System.Xml;
using System.Xml.Serialization;

namespace RollsMary.Share.Global {

    public static class Func {
        private static Dictionary<Type, int> __typeKeyDictionary = new Dictionary<Type, int>();

        public static string Get_IncrementTypeKey(Type pType) {
            if (__typeKeyDictionary.ContainsKey(pType))
                __typeKeyDictionary[pType]++;
            else
                __typeKeyDictionary.Add(pType, 1);

            string _key = pType.Namespace + "." + pType.ToString();

            return _key + "_" + __typeKeyDictionary[pType].ToString();
        }

        public static string Get_OrgTypeKey(Type pType) {
            if (!__typeKeyDictionary.ContainsKey(pType))
                __typeKeyDictionary.Add(pType, 1);

            string _key = pType.Namespace + "." + pType.ToString();

            return _key + "_" + __typeKeyDictionary[pType].ToString();
        }

        public static string Get_RealKey<T>(string pKey) where T : class {
            if (string.IsNullOrEmpty(pKey)) {
                return Get_IncrementTypeKey(typeof(T));
            } else {
                return pKey;
            }
        }

        public static List<string> ExtractFromString(string pText, string pStartString, string pEndString) {
            List<string> _matched = new List<string>();
            int _indexStart = 0, _indexEnd = 0;
            bool _exit = false;

            while (!_exit) {
                _indexStart = pText.IndexOf(pStartString);
                _indexEnd = pText.IndexOf(pEndString);

                if (_indexStart >= _indexEnd)
                    return _matched;

                if (_indexStart != -1 && _indexEnd != -1) {
                    _matched.Add(pText.Substring(_indexStart + pStartString.Length,
                        _indexEnd - _indexStart - pStartString.Length));

                    pText = pText.Substring(_indexEnd + pEndString.Length);
                } else
                    _exit = true;
            }
            return _matched;
        }

        public static char GetCharFromFormsKeyEvent(System.Windows.Forms.KeyEventArgs e) {
            int keyValue = e.KeyValue;
            if (!e.Shift && keyValue >= (int)System.Windows.Forms.Keys.A && keyValue <= (int)System.Windows.Forms.Keys.Z)
                return (char)(keyValue + 32);
            return (char)keyValue;
        }

        public static List<Models.Option> Get_ValueSource(string pType, bool pSelectAll = false, char pCanSelect = 'Y') {
            List<Models.Option> _lst = new List<Models.Option>();

            if (pSelectAll) {
                _lst.Add(new Models.Option() { Key = "", Title = Lang.global_txtSelectAll });
            }

            foreach (mLookupModel item in SysInfo.mLookup.Where(q => q.wType == pType && q.wLang == SysInfo.LANGUAGE && (q.wCanSelect == pCanSelect || pCanSelect == 'N')).OrderBy(o => o.wSeqNo)) {
                _lst.Add(new Models.Option() { Key = item.wCode, Title = item.wTitle });
            }

            return _lst;
        }
        /// <summary>
        /// Get_ValueSource 過濾wUserLineGrp 
        /// </summary>
        public static List<Models.Option> Get_ValueSourceLineGrp(string pType, bool pSelectAll = false, char pCanSelect = 'Y') {
            List<Models.Option> _lst = new List<Models.Option>();

            if (pSelectAll) {
                _lst.Add(new Models.Option() { Key = "", Title = Lang.global_txtSelectAll });
            }

            foreach (mLookupModel item in SysInfo.mLookupLineGrp.Where(q => q.wType == pType && q.wLang == SysInfo.LANGUAGE && (q.wCanSelect == pCanSelect || pCanSelect == 'N')).OrderBy(o => o.wSeqNo)) {
                _lst.Add(new Models.Option() { Key = item.wCode, Title = item.wTitle });
            }

            return _lst;
        }


        public static List<Models.Option> Get_ValueSourceByStartsWith(string pType, bool pSelectAll = false) {
            List<Models.Option> _lst = new List<Models.Option>();

            if (pSelectAll) {
                _lst.Add(new Models.Option() { Key = "", Title = Lang.global_txtSelectAll });
            }

            foreach (Share.Models.mLookupModel item in SysInfo.mLookup.Where(q => q.wType.IndexOf(pType) == 0 && q.wLang == SysInfo.LANGUAGE).OrderBy(o => o.wSeqNo)) {
                _lst.Add(new Models.Option() { Key = item.wCode, Title = item.wTitle, wDescr = item.wDescr });
            }

            return _lst;
        }

        public static string GetOptionTitleByKey(string pKey, List<Models.Option> pOptionList) {
            string _title = pOptionList.Where(s => s.Key == pKey).Select(s => s.Title).FirstOrDefault();
            return _title;
        }

        public static List<mLevelSetModel> Get_LevelSet(string pIsHidden, bool pSelectAll = false) {
            List<mLevelSetModel> _lst = SysInfo.mLevelSet.Where(p => p.wHidden.ToString() == pIsHidden).ToList();

            if (pSelectAll) {
                _lst.Insert(0, new mLevelSetModel() { wAgentLevel = ConstantString.INTVALUE_0, wCName = Lang.global_txtSelectAll });
            }

            return _lst;
        }

        public static string StringToNonCaseSensitive(string pString, bool pIsUpper, char pIndicateChar) {
            string _rtn = "";

            foreach (char _c in pString) {
                if (pIsUpper)
                    _rtn += char.IsLower(_c) ? (pIndicateChar.ToString() + char.ToUpper(_c).ToString()) : _c.ToString();
                else if (!pIsUpper)
                    _rtn += char.IsUpper(_c) ? (pIndicateChar.ToString() + char.ToLower(_c).ToString()) : _c.ToString();
            }

            return _rtn;
        }

        public static string StringToCaseSensitive(string pString, bool pIsUpper, char pIndicateChar) {
            string _rtn = "";

            bool _convertNextChar = false;

            foreach (char _c in pString) {
                if (_c == pIndicateChar) {
                    _convertNextChar = true;
                    continue;
                }

                _rtn += _convertNextChar ? (pIsUpper ? char.ToLower(_c).ToString() : char.ToUpper(_c).ToString()) : (pIsUpper ? char.ToUpper(_c).ToString() : char.ToLower(_c).ToString());
                _convertNextChar = false;
            }

            return _rtn.Replace(((char)160).ToString(), "").Replace(((char)32).ToString(), "");
        }

        public static Bitmap BitmapImage2Bitmap(BitmapImage pBitmapImage) {
            using (MemoryStream outStream = new MemoryStream()) {
                PngBitmapEncoder _enc = new PngBitmapEncoder();
                _enc.Frames.Add(BitmapFrame.Create(pBitmapImage));
                _enc.Save(outStream);
                Bitmap _bitmap = new Bitmap(outStream);

                return new Bitmap(_bitmap);
            }
        }

        public static BitmapImage BitmapToBitmapImage(Bitmap pBitmap) {
            using (MemoryStream ms = new MemoryStream()) {
                pBitmap.Save(ms, ImageFormat.Png);
                ms.Position = 0;
                BitmapImage _bitmapImage = new BitmapImage();
                _bitmapImage.BeginInit();
                _bitmapImage.StreamSource = new MemoryStream(ms.ToArray());
                _bitmapImage.CacheOption = BitmapCacheOption.OnLoad;
                _bitmapImage.EndInit();

                return _bitmapImage;
            }
        }

        public static char ActionBitwiseToActionString(ActionType pBitwise) {
            if ((pBitwise & ActionType.INSERT) == ActionType.INSERT)
                return Constants.ConstantString.ACTIONTYPE_INSERT[0];
            else if ((pBitwise & ActionType.EDIT) == ActionType.EDIT)
                return Constants.ConstantString.ACTIONTYPE_UPDATE[0];
            else if ((pBitwise & ActionType.DELETE) == ActionType.DELETE)
                return Constants.ConstantString.ACTIONTYPE_DELETE[0];

            return '\0';
        }

        /// <summary>
        /// 將萬轉為金額，result = value * 10000
        /// </summary>
        public static decimal GetValueMultiBase(decimal? pValue, int pBase = 10000) {
            decimal _result = (pValue ?? 0) * pBase;
            return _result;
        }


        public static Type GetTableType(DataTable DTable) {
            // Create needed TypeBuilder helpers
            AppDomain myDomain = Thread.GetDomain();
            AssemblyName myAsmName = new AssemblyName("Anonymous");
            AssemblyBuilder myAsmBuilder = myDomain.DefineDynamicAssembly(myAsmName, AssemblyBuilderAccess.Run);

            ModuleBuilder myModBuilder = myAsmBuilder.DefineDynamicModule(myAsmName.Name);
            TypeBuilder myTypeBuilder = myModBuilder.DefineType(DTable.TableName, TypeAttributes.Public);

            foreach (DataColumn col in DTable.Columns) {
                var PropertyName = col.ColumnName;
                var PropertyType = col.DataType;

                FieldBuilder PropertyFieldBuilder = myTypeBuilder.DefineField("_" + PropertyName.ToLower(), PropertyType, FieldAttributes.Private);

                PropertyBuilder PBuilder = myTypeBuilder.DefineProperty(PropertyName, System.Reflection.PropertyAttributes.HasDefault, col.DataType, null);

                MethodAttributes getSetAttr = MethodAttributes.Public | MethodAttributes.SpecialName | MethodAttributes.HideBySig;

                MethodBuilder getPropertyBuilder = myTypeBuilder.DefineMethod("get" + PropertyName, getSetAttr, col.DataType, Type.EmptyTypes);

                // Constructing IL Code for get and set Methods.
                ILGenerator GetPropGenerator = getPropertyBuilder.GetILGenerator();

                GetPropGenerator.Emit(OpCodes.Ldarg_0);
                GetPropGenerator.Emit(OpCodes.Ldfld, PropertyFieldBuilder);
                GetPropGenerator.Emit(OpCodes.Ret);

                MethodBuilder setPropertyBuulder = myTypeBuilder.DefineMethod("set_" + PropertyName, getSetAttr, null, new Type[] { col.DataType });

                ILGenerator SetPropGenerator = setPropertyBuulder.GetILGenerator();

                SetPropGenerator.Emit(OpCodes.Ldarg_0);
                SetPropGenerator.Emit(OpCodes.Ldarg_1);
                SetPropGenerator.Emit(OpCodes.Stfld, PropertyFieldBuilder);
                SetPropGenerator.Emit(OpCodes.Ret);

                PBuilder.SetGetMethod(getPropertyBuilder);

                PBuilder.SetSetMethod(setPropertyBuulder);
            }

            ConstructorInfo objCtor = typeof(object).GetConstructor(new Type[-1 + 1]);
            ConstructorBuilder pointCtor = myTypeBuilder.DefineConstructor(MethodAttributes.Public, CallingConventions.Standard, Type.EmptyTypes);

            ILGenerator ctorIL = pointCtor.GetILGenerator();

            // Constructing IL Code for the Type Constructor.
            ctorIL.Emit(OpCodes.Ldarg_0);
            ctorIL.Emit(OpCodes.Call, objCtor);
            ctorIL.Emit(OpCodes.Ret);

            return myTypeBuilder.CreateType();
        }

        public static List<T> DataTableToList<T>(this DataTable table) where T : class, new() {
            try {
                List<T> list = new List<T>();

                foreach (var row in table.AsEnumerable()) {
                    T obj = new T();

                    foreach (var prop in obj.GetType().GetProperties()) {
                        try {
                            PropertyInfo propertyInfo = obj.GetType().GetProperty(prop.Name);

                            Type _t = Nullable.GetUnderlyingType(propertyInfo.PropertyType) ?? propertyInfo.PropertyType;

                            if (row.Table.Columns.Contains(prop.Name)) {
                                object _safeValue = (row[prop.Name] == DBNull.Value) ? null : Convert.ChangeType(row[prop.Name], _t);
                                propertyInfo.SetValue(obj, _safeValue, null);
                            }
                        } catch {
                            continue;
                        }
                    }

                    list.Add(obj);
                }

                return list;
            } catch {
                return null;
            }
        }

        public static decimal GetValueByBase(decimal? pValue, int pBase = 10000) {
            decimal _result = (pValue ?? 0) / pBase;
            return _result;
        }

        public static bool OnDataGridSorting(DataGridSortingEventArgs e, LastDataGridSortingModel pLastSortArg, string pFunctionCd, string pDataType = "") {
            if (e == null || pLastSortArg == null || pFunctionCd == null) {
                return false;
            }

            string _availableSort = string.Empty;
            string _sortingParam = e.Column.SortMemberPath;
            List<Share.Models.FunctionSortModel> _fsmLst = SysInfo.FunctionSortList.Where(w => w.wFunctionCd == pFunctionCd).ToList();
            FunctionSortModel _currentSort = null;
            if (_fsmLst != null && _fsmLst.Count() > 1 && !string.IsNullOrEmpty(pDataType)) {
                _currentSort = _fsmLst.Where(s => s.wDataType == pDataType).FirstOrDefault();
            }
            if (_currentSort == null) {
                _currentSort = _fsmLst.FirstOrDefault();
            }
            if (_currentSort == null) {
                return false;
            } else {
                _availableSort = _currentSort.wAvailableSort;
                if (_availableSort.IndexOf(string.Format("|{0}_DESC|", _sortingParam)) < 0) {
                    return false;
                }
            }

            if (_sortingParam == pLastSortArg.SortMemberPath) {
                if (pLastSortArg.SortDirection == ListSortDirection.Ascending) {
                    e.Column.SortDirection = ListSortDirection.Descending;
                } else {
                    e.Column.SortDirection = ListSortDirection.Ascending;
                }
            } else {
                e.Column.SortDirection = ListSortDirection.Ascending;
            }

            if (pLastSortArg.DataGridColumn != null) {
                string _strHeader = pLastSortArg.DataGridColumn.Header.ToString();
                if (_strHeader.Contains("▼"))
                    pLastSortArg.DataGridColumn.Header = _strHeader.Substring(0, _strHeader.IndexOf("▼"));
                else if (_strHeader.Contains("▲"))
                    pLastSortArg.DataGridColumn.Header = _strHeader.Substring(0, _strHeader.IndexOf("▲"));
            }
            e.Column.Header = e.Column.Header.ToString() + (e.Column.SortDirection == ListSortDirection.Ascending ? "▲" : "▼");

            pLastSortArg.SortDirection = e.Column.SortDirection ?? ListSortDirection.Ascending;
            pLastSortArg.SortMemberPath = e.Column.SortMemberPath;
            pLastSortArg.DataGridColumn = e.Column;

            return true;

        }

        public static string FormatAmtString(decimal amt, string writtenLang, string numFormat, char needAmtUnit) {
            /* usage    amt            the number to be converted;
             *          writtenLang    the langCode this sms is used;
             *          numformat      number formatting, default "#,##0.####"
             *          needAmtUnit    'Y' if the quantifier need to add eg: 萬, million(s)
             */
            string _rtn = "";
            numFormat = string.IsNullOrEmpty(numFormat) ? ConstantString.STR_AMT_FORMAT : numFormat;
            string _amtUnit = "";
            if (needAmtUnit == 'Y')
                _amtUnit = (writtenLang == "ENG") ? " " + "<wtxtMil>" : "<wtxtTenK>";

            if (writtenLang == "HKG" || writtenLang == "CHN") {
                _rtn = Convert10kToMil(amt, writtenLang).ToString(numFormat) + _amtUnit;
            } else
                if (needAmtUnit == 'Y') {
                _rtn = "($" + Convert10kToMil(amt, writtenLang).ToString(numFormat) + ")" + _amtUnit;
            } else {
                _rtn = "$" + Convert10kToMil(amt, writtenLang).ToString(numFormat) + _amtUnit;
            }

            return _rtn;
        }

        /// <summary>
        /// Copied from Rollex, marked for review
        /// </summary>
        /// <param name="pAmt"></param>
        /// <param name="pWrittenLang"></param>
        /// <param name="pNumFormat"></param>
        /// <param name="pNeedAmtUnit"></param>
        /// <returns></returns>
        public static string FormatAmtWithBillionString(decimal pAmt, string pWrittenLang, string pNumFormat, char pNeedAmtUnit) {
            /* usage    amt            the number to be converted;
             *          writtenLang    the langCode this sms is used;
             *          numformat      number formatting, default "#,##0.####"
             *          needAmtUnit    'Y' if the quantifier need to add eg: 萬, million(s)
             */
            //string _rtn = "";
            //pNumFormat = string.IsNullOrEmpty(pNumFormat) ? ConstantString.STR_AMT_FORMAT : pNumFormat;
            //string _amtUnit = "";
            //if (pNeedAmtUnit == 'Y') {
            //    _amtUnit = (pWrittenLang == "HKG" || pWrittenLang == "CHN") ? "<wtxtTenK>" : " " + "<wtxtMil>";
            //    if (pAmt >= 10000) {
            //        _amtUnit = (pWrittenLang == "HKG" || pWrittenLang == "CHN") ? "<wtxtOneHundM>" : " " + "<wtxtBillion>";
            //    }
            //}

            //if (pWrittenLang == "HKG" || pWrittenLang == "CHN") {
            //    if (pAmt >= 10000) {
            //        _rtn = ((Convert10kToMil(pAmt, pWrittenLang)) / 10000).ToString(pNumFormat) + _amtUnit;
            //    }
            //    else {
            //        _rtn = Convert10kToMil(pAmt, pWrittenLang).ToString(pNumFormat) + _amtUnit;
            //    }
            //}
            //else {
            //    if (pAmt >= 10000) {
            //        _rtn = " " + (Convert10kToMil(pAmt, pWrittenLang) / 1000).ToString(pNumFormat) + _amtUnit;
            //    }
            //    else {
            //        _rtn = " " + Convert10kToMil(pAmt, pWrittenLang).ToString(pNumFormat) + _amtUnit;
            //    }
            //}

            //return _rtn;
            return SMSFormatAmtWithBillionString(pAmt, pWrittenLang, pNumFormat, pNeedAmtUnit);
        }

        public static string SMSFormatAmtWithBillionString(decimal pAmt, string pWrittenLang, string pNumFormat, char pNeedAmtUnit) {
            string _rtn = "";
            pNumFormat = string.IsNullOrEmpty(pNumFormat) ? ConstantString.STR_AMT_FORMAT_SMSBillion : pNumFormat;
            string _amtUnit = "";
            if (pNeedAmtUnit == 'Y') {
                _amtUnit = (pWrittenLang == "ENG") ? " " + "<wtxtMil>" : "<wtxtTenK>";
                if (pAmt >= 10000 || pAmt <= -10000) {
                    _amtUnit = (pWrittenLang == "ENG") ? " " + "<wtxtBillion>" : "<wtxtOneHundM>";
                }
            }

            if (pWrittenLang == "ENG") {
                if (pAmt >= 10000 || pAmt <= -10000) {
                    _rtn = " " + (Convert10kToMil(pAmt, pWrittenLang) / 1000).ToString(ConstantString.STR_AMT_FORMAT_SMSBillion) + _amtUnit;
                } else {
                    _rtn = " " + Convert10kToMil(pAmt, pWrittenLang).ToString(pNumFormat) + _amtUnit;
                }
            } else {
                if (pAmt >= 10000 || pAmt <= -10000) {
                    _rtn = ((Convert10kToMil(pAmt, pWrittenLang)) / 10000).ToString(ConstantString.STR_AMT_FORMAT_SMSBillion) + _amtUnit;
                } else {
                    _rtn = Convert10kToMil(pAmt, pWrittenLang).ToString(pNumFormat) + _amtUnit;
                }
            }

            return _rtn;
        }

        public static string ConvertSMSDataAmt(decimal prev, decimal curr, string fieldName, string prevType, string currType, string writtenLang) {
            string _rtn = "";
            int _base = 10000;
            string _prevtypeName = "";
            string _currtypeName = "";
            string pNumFormat = ConstantString.STR_AMT_FORMAT;
            _prevtypeName = (prevType == "1" ? "<wtxtCommon>" : prevType == "2" ? "<wtxtSettleAlone>" : FormatAmtString((prev / _base), writtenLang, pNumFormat, 'N'));
            _currtypeName = (currType == "1" ? "<wtxtCommon>" : currType == "2" ? "<wtxtSettleAlone>" : FormatAmtString((curr / _base), writtenLang, pNumFormat, 'N'));
            string langJP = WrittenLang.JPN.ToString(), langKO = WrittenLang.KOR.ToString();
            switch (fieldName) {
                case "wCreditAmtForeign":
                case "wCreditAmtYellow":
                    if ((prev == -1 || prev == 0) && curr == 0 && prevType == currType) {
                        if (currType == "1") _rtn = "<wtxtCommon>";
                        else if (currType == "2") _rtn = "<wtxtSettleAlone>";
                        else _rtn = "--"; // logically should not be here...
                    } else if ((prev == -1 && curr != -1) || (prev == curr && currType == "0" && prevType == "0")) {
                        _rtn = FormatAmtString((curr / _base), writtenLang, ConstantString.STR_AMT_FORMAT, 'Y');
                    } else if (writtenLang.Equals(langJP) || writtenLang.Equals(langKO)) {
                        _rtn = (prev == 0 ? _prevtypeName : FormatAmtString((prev / _base), writtenLang, pNumFormat, 'N')) + " <wtxtFr> " +
                                 (curr == 0 ? _currtypeName : FormatAmtString((curr / _base), writtenLang, pNumFormat, 'N')) + " <wtxtChangeTo>";
                    } else {
                        _rtn = "<wtxtFr>" + " " + (prev == 0 ? _prevtypeName : FormatAmtString((prev / _base), writtenLang, pNumFormat, 'N')) + " " +
                               "<wtxtChangeTo>" + " " + (curr == 0 ? _currtypeName : FormatAmtString((curr / _base), writtenLang, pNumFormat, 'N'));
                    }
                    break;

                default: // all other cases
                    if ((prev == -1 || prev == 0) && curr == 0) {
                        _rtn = "0";
                    } else if ((prev == -1 && curr != -1) || (prev == curr)) {
                        _rtn = (curr / _base).ToString(pNumFormat);
                    } else if (writtenLang.Equals(langJP) || writtenLang.Equals(langKO)) {
                        _rtn = (prev == 0 ? "0" : FormatAmtString((prev / _base), writtenLang, pNumFormat, 'N')) + " <wtxtFr> " +
                                 (curr == 0 ? "0" : FormatAmtString((curr / _base), writtenLang, pNumFormat, 'N')) + " <wtxtChangeTo>";
                    } else {
                        _rtn = "<wtxtFr>" + " " + (prev == 0 ? "0" : FormatAmtString((prev / _base), writtenLang, pNumFormat, 'N')) + " " +
                               "<wtxtChangeTo>" + " " + (curr == 0 ? "0" : FormatAmtString((curr / _base), writtenLang, pNumFormat, 'N'));
                    }
                    break;
            }
            return _rtn;
        }

        /// <summary>
        /// Copied from Rollex, marked for review
        /// </summary>
        /// <param name="pAmt"></param>
        /// <param name="pWrittenLang"></param>
        /// <returns></returns>
        public static decimal Convert10kToMil(decimal pAmt, string pWrittenLang) {
            /* usage    amt            the number to be converted;
             *          writtenLang    the langCode this sms is used;
             */
            if (pWrittenLang == "ENG") {
                return (decimal)pAmt / 100;
            } else
                return pAmt;
        }

        public static string ConvertDateFormat(DateTime _date, string _format, string _isUCTCode) {
            string _utcCode = "";
            if (_isUCTCode == "Y") {
                _utcCode = " " + DateTime.Now.ToString("\"UTC\"z");
            }

            return ((DateTime)DateTimeToLocal(_date, null, null, null)).ToString(_format) + _utcCode;
        }

        public static string ConvertSum(string str) {
            if (!IsPositveDecimal(str)) {
                int itmp;
                if (int.TryParse(str, out itmp)) {
                    if (itmp == 0) {
                        return Lang.zero + Lang.tenk;
                    } else {
                        //負數
                        return Lang.Negative + ConvertSum(Math.Abs(Double.Parse(str)).ToString());
                    }
                }
                return Lang.msgNotPositiveNumber;
            }
            if (Double.Parse(str) > 999999999999.99)
                return Lang.msgNumTooLarge;
            char[] ch = new char[1];
            ch[0] = '.'; //小數點
            string[] splitstr = null; //定義按小數點分割後的字符串數組
            splitstr = str.Split(ch[0]);//按小數點分割字符串
            if (splitstr.Length == 1) //只有整數部分
                return ConvertData(str) + Lang.dollarWhole;
            else //有小數部分
            {
                string rstr;
                rstr = ConvertData(splitstr[0]) + Lang.dollar;//轉換整數部分
                rstr += ConvertXiaoShu(splitstr[1]);//轉換小數部分
                return rstr;
            }
        }

        public static DateTime DateTimeToLocal(object value, Type targetType, object parameter, CultureInfo culture) {
            if (((DateTime)value) == DateTime.MinValue) return DateTime.MinValue;
            DateTime _utcData = ((DateTime)value).AddHours(-8);
            DateTime _utcDateTime = new DateTime(_utcData.Year, _utcData.Month, _utcData.Day, _utcData.Hour, _utcData.Minute, _utcData.Second, _utcData.Millisecond, DateTimeKind.Utc);
            return TimeZoneInfo.ConvertTime(_utcDateTime, TimeZoneInfo.Local);
        }

        /// <summary>
        /// 判斷是否是正數字字符串
        /// </summary>
        /// <param name="str"> 判斷字符串</param>
        /// <returns>如果是數字，返回true，否則返回false</returns>
        private static bool IsPositveDecimal(string str) {
            Decimal d;
            try {
                d = Decimal.Parse(str);
            } catch (Exception) {
                return false;
            }
            if (d > 0)
                return true;
            else
                return false;
        }

        /// <summary>
        /// 轉換數字（整數）
        /// </summary>
        /// <param name="str">需要轉換的整數數字字符串</param>
        /// <returns>轉換成中文大寫後的字符串</returns>
        private static string ConvertData(string str) {
            string tmpstr = "";
            string rstr = "";
            int strlen = str.Length;
            if (strlen <= 4)//數字長度小於四位
            {
                rstr = ConvertDigit(str);
            } else {
                if (strlen <= 8)//數字長度大於四位，小於八位
                {
                    tmpstr = str.Substring(strlen - 4, 4);//先截取最後四位數字
                    rstr = ConvertDigit(tmpstr);//轉換最後四位數字
                    tmpstr = str.Substring(0, strlen - 4);//截取其余數字
                    //將兩次轉換的數字加上萬後相連接
                    rstr = String.Concat(ConvertDigit(tmpstr) + Lang.tenk, rstr);
                    rstr = rstr.Replace(Lang.zeroTenk, Lang.tenk);
                    rstr = rstr.Replace(Lang.zeroZero, Lang.zero);
                } else
                    if (strlen <= 12)//數字長度大於八位，小於十二位
                    {
                    tmpstr = str.Substring(strlen - 4, 4);//先截取最後四位數字
                    rstr = ConvertDigit(tmpstr);//轉換最後四位數字
                    tmpstr = str.Substring(strlen - 8, 4);//再截取四位數字
                    rstr = String.Concat(ConvertDigit(tmpstr) + Lang.tenk, rstr);
                    tmpstr = str.Substring(0, strlen - 8);
                    rstr = String.Concat(ConvertDigit(tmpstr) + Lang.hundredm, rstr);
                    rstr = rstr.Replace(Lang.zeroHundredm, Lang.hundredm);
                    rstr = rstr.Replace(Lang.zeroTenk, Lang.tenk);
                    rstr = rstr.Replace(Lang.zeroZero, Lang.zero);
                    rstr = rstr.Replace(Lang.hundredm + Lang.tenk, Lang.hundredm); // remove 萬 if no 萬的數字, i.e 億萬 -> 億
                                                                                   //rstr = rstr.Replace(Lang.zeroZero, Lang.zero);
                }
            }
            strlen = rstr.Length;
            if (strlen >= 2) {
                switch (rstr.Substring(strlen - 2, 2)) {
                    case "佰零": rstr = rstr.Substring(0, strlen - 2) + Lang.hundred; break;
                    case "仟零": rstr = rstr.Substring(0, strlen - 2) + Lang.thousand; break;
                    case "萬零": rstr = rstr.Substring(0, strlen - 2) + Lang.tenk; break;
                    case "億零": rstr = rstr.Substring(0, strlen - 2) + Lang.hundredm; break;
                }
            }

            return rstr;
        }

        /// <summary>
        /// 轉換數字（小數部分）
        /// </summary>
        /// <param name="str">需要轉換的小數部分數字字符串</param>
        /// <returns>轉換成中文大寫後的字符串</returns>
        private static string ConvertXiaoShu(string str) {
            int strlen = str.Length;
            string rstr;
            if (strlen == 1) {
                rstr = ConvertChinese(str) + Lang.tenCent;
                return rstr;
            } else {
                string tmpstr = str.Substring(0, 1);
                rstr = ConvertChinese(tmpstr) + Lang.tenCent;
                tmpstr = str.Substring(1, 1);
                rstr += ConvertChinese(tmpstr) + Lang.cent;
                rstr = rstr.Replace(Lang.zeroCent, "");
                rstr = rstr.Replace(Lang.zeroTenCent, "");
                return rstr;
            }
        }

        /// <summary>
        /// 轉換數字
        /// </summary>
        /// <param name="str">轉換的字符串（四位以內）</param>
        /// <returns></returns>
        private static string ConvertDigit(string str) {
            int strlen = str.Length;
            string rstr = "";
            switch (strlen) {
                case 1: rstr = ConvertChinese(str); break;
                case 2: rstr = Convert2Digit(str); break;
                case 3: rstr = Convert3Digit(str); break;
                case 4: rstr = Convert4Digit(str); break;
            }
            rstr = rstr.Replace(Lang.tenZero, Lang.ten);
            strlen = rstr.Length;

            return rstr;
        }

        /// <summary>
        /// 將一位數字轉換成中文大寫數字
        /// </summary>
        private static string ConvertChinese(string str) {
            //"零壹貳三肆伍陸柒捌玖拾佰仟萬億圓整角分"
            string cstr = "";
            switch (str) {
                case "0": cstr = Lang.zero; break;
                case "1": cstr = Lang.one; break;
                case "2": cstr = Lang.two; break;
                case "3": cstr = Lang.three; break;
                case "4": cstr = Lang.four; break;
                case "5": cstr = Lang.five; break;
                case "6": cstr = Lang.six; break;
                case "7": cstr = Lang.seven; break;
                case "8": cstr = Lang.eight; break;
                case "9": cstr = Lang.nine; break;
            }
            return (cstr);
        }

        /// <summary>
        /// 轉換二位數字
        /// </summary>
        private static string Convert2Digit(string str) {
            string str1 = str.Substring(0, 1);
            string str2 = str.Substring(1, 1);
            string rstring = "";
            rstring += ConvertChinese(str1) + Lang.ten;
            rstring += ConvertChinese(str2);
            rstring = rstring.Replace(Lang.zeroTen, Lang.zero);
            rstring = rstring.Replace(Lang.zeroZero, Lang.zero);
            return rstring;
        }

        /// <summary>
        /// 轉換三位數字
        /// </summary>
        private static string Convert3Digit(string str) {
            string str1 = str.Substring(0, 1);
            string str2 = str.Substring(1, 1);
            string str3 = str.Substring(2, 1);
            string rstring = "";
            rstring += ConvertChinese(str1) + Lang.hundred;
            rstring += ConvertChinese(str2) + Lang.ten;
            rstring += ConvertChinese(str3);
            rstring = rstring.Replace(Lang.zeroHundred, Lang.zero);
            rstring = rstring.Replace(Lang.zeroTen, Lang.zero);
            rstring = rstring.Replace(Lang.zeroZero, Lang.zero);
            rstring = rstring.Replace(Lang.zeroZero, Lang.zero);
            return rstring;
        }

        /// <summary>
        /// 轉換四位數字
        /// </summary>
        private static string Convert4Digit(string str) {
            string str1 = str.Substring(0, 1);
            string str2 = str.Substring(1, 1);
            string str3 = str.Substring(2, 1);
            string str4 = str.Substring(3, 1);
            string rstring = "";
            rstring += ConvertChinese(str1) + Lang.thousand;
            rstring += ConvertChinese(str2) + Lang.hundred;
            rstring += ConvertChinese(str3) + Lang.ten;
            rstring += ConvertChinese(str4);
            rstring = rstring.Replace(Lang.zeroThousand, Lang.zero);
            rstring = rstring.Replace(Lang.zeroHundred, Lang.zero);
            rstring = rstring.Replace(Lang.zeroTen, Lang.zero);
            rstring = rstring.Replace(Lang.zeroZero, Lang.zero);
            rstring = rstring.Replace(Lang.zeroZero, Lang.zero);
            rstring = rstring.Replace(Lang.zeroZero, Lang.zero);
            return rstring;
        }

        /// <summary>
        /// This method is used to convert string value into the long/int64 data type. If conversion fails then it returns 0 back to caller.
        /// </summary>
        /// <param name="pInputValue">string value for the long date type value</param>
        /// <returns>Int64/long data type value.</returns>
        public static Int64 ConvertStringToInt64(string pInputValue) {
            Int64 convertedValue = 0;
            Int64.TryParse(pInputValue, out convertedValue);
            return convertedValue;
        }

        /// <summary>
        /// Get the UIElement that is in the container at the point specified
        /// </summary>
        /// <param name="container"></param>
        /// <param name="position"></param>
        /// <returns></returns>
        public static UIElement GetUIElement(ItemsControl container, System.Windows.Point position) {
            UIElement elementAtPosition = container.InputHitTest(position) as UIElement;
            //move up the UI tree until you find the actual UIElement that is the Item of the container
            if (elementAtPosition != null) {
                while (elementAtPosition != null) {
                    object testUIElement = container.ItemContainerGenerator.ItemFromContainer(elementAtPosition);
                    if (testUIElement != DependencyProperty.UnsetValue) //if found the UIElement
                    {
                        return elementAtPosition;
                    } else {
                        elementAtPosition = VisualTreeHelper.GetParent(elementAtPosition) as UIElement;
                    }
                }
            }
            return null;
        }

        /// <summary>
        /// Determines if the relative position is above the UIElement in the coordinate
        /// </summary>
        /// <param name="i"></param>
        /// <param name="relativePosition"></param>
        /// <returns></returns>
        public static bool IsPositionAboveElement(UIElement i, System.Windows.Point relativePosition) {
            if (relativePosition != null)
                if (relativePosition.Y < ((FrameworkElement)i).ActualHeight / 2) //if above
                    return true;
            return false;
        }

        /// <summary>
        /// Recursive function to obtain outer Canvas
        /// </summary>
        /// <param name="pControl"></param>
        /// <param name="pMaxLevelOfControl"></param>
        /// <returns></returns>
        public static Canvas FindParentCanvas(DependencyObject pControl, int pMaxLevelOfControl = 3) {
            Canvas _rtn = null;

            if (pMaxLevelOfControl <= 0 || pControl == null)
                return null;

            DependencyObject _do = VisualTreeHelper.GetParent(pControl);

            if (_do != null) {
                _rtn = _do as Canvas;

                if (_rtn == null) {
                    _rtn = FindParentCanvas(_do, pMaxLevelOfControl - 1);
                }
            } else {
                _rtn = null;
            }
            return _rtn;
        }

        /// <summary>
        /// Recursive function to obtain outer ContentPresenter
        /// </summary>
        /// <param name="pControl"></param>
        /// <param name="pMaxLevelOfControl"></param>
        /// <returns></returns>
        public static ContentPresenter FindParentContentPresenter(DependencyObject pControl, int pMaxLevelOfControl = 3) {
            ContentPresenter _rtn = null;

            if (pMaxLevelOfControl <= 0 || pControl == null)
                return null;

            DependencyObject _do = VisualTreeHelper.GetParent(pControl);

            if (_do != null) {
                _rtn = _do as ContentPresenter;

                if (_rtn == null) {
                    _rtn = FindParentContentPresenter(_do, pMaxLevelOfControl - 1);
                }
            } else {
                _rtn = null;
            }
            return _rtn;
        }

        public static string GetFunctionCodeLang(string pFunctionCd) {
            //type***_Core
            string _key = string.Format("type{0}_Core", pFunctionCd as string);
            string _langStr = Utils.GetLangByKey(_key);
            if (_key.Equals(_langStr)) {
                //typeRMARKERRPT_Report
                string _keyReport = string.Format("type{0}_Report", pFunctionCd as string);
                string _langReportStr = Utils.GetLangByKey(_keyReport);
                if (!_keyReport.Equals(_langReportStr)) {
                    _langStr = _langReportStr;
                } else {
                    //ReportGrp
                    string _keyReportGrp = string.Format("type{0}_ReportGrp", pFunctionCd as string);
                    string _langReportGrpStr = Utils.GetLangByKey(_keyReportGrp);
                    if (!_keyReportGrp.Equals(_langReportGrpStr)) {
                        _langStr = _langReportGrpStr;
                    } else {
                        //txt
                        string _keyText = string.Format("txt{0}", pFunctionCd as string);
                        string _langTextStr = Utils.GetLangByKey(_keyText);
                        if (!_keyText.Equals(_langTextStr)) {
                            _langStr = _langTextStr;
                        }
                    }
                }
            }

            return _langStr;
        }

        public static string SHA1(string code) {
            string _salt = Lang.wSalt;
            Hash _hash = new Hash(Hash.ServiceProviderEnum.SHA1);
            _hash.Salt = _salt;
            return _hash.Encrypt(code);
        }

        public static string GetListViewTag(object pListView) {
            ListView _listView = (pListView as ListView);
            string _tag = (_listView.Tag == null) ? string.Empty : _listView.Tag.ToString();
            return _tag;
        }

        public static string GetListViewName(object pListView) {
            ListView _listView = (pListView as ListView);
            string _name = _listView.Name;
            return _name;
        }

        public static string GetFormatSearchPanelTextValue(string pName, string pValue) {
            return string.Format("{0}:{1}, ", pName, pValue);
        }

        public static class MathExt {

            // 0 - Round Up, 1 - Round down,
            public static decimal Round(decimal d, int mode) {
                return MathExt.Round(d, 0, mode);
            }

            public static double Round(double d, int mode) {
                return MathExt.Round(d, 0, mode);
            }

            /// <summary>
            /// Rounds using arithmetic (5 rounds up) symmetrical (up is away from zero) rounding
            /// </summary>
            /// <param name="d">A Decimal number to be rounded.</param>
            /// <param name="decimals">The number of significant fractional digits (precision) in the return value.</param>
            /// <returns>The number nearest d with precision equal to decimals. If d is halfway between two numbers, then the nearest whole number away from zero is returned.</returns>
            public static decimal Round(decimal d, int decimals, int mode) {
                decimal _factor = Convert.ToDecimal(Math.Pow(10, decimals));
                int _sign = Math.Sign(d);
                if (mode == 0) {
                    return Decimal.Truncate(d * _factor + 0.5m * _sign) / _factor;
                } else {
                    return Decimal.Truncate(d * _factor) / _factor;
                }
            }

            public static double Round(double d, int decimals, int mode) {
                decimal _result = 0;
                decimal _factor = Convert.ToDecimal(Math.Pow(10, decimals));
                int _sign = Math.Sign(d);
                if (mode == 0) {
                    _result = Decimal.Truncate(Convert.ToDecimal(d) * _factor + 0.5m * _sign) / _factor;
                    return Convert.ToDouble(_result);
                } else {
                    _result = Decimal.Truncate(Convert.ToDecimal(d) * _factor) / _factor;
                    return Convert.ToDouble(_result);
                }
            }
        }
        /// <summary>
        /// 去掉字符串 后面的部份，e.g.","號
        /// e.g. "853,86," --> "853,86"
        /// </summary>
        /// <param name="pStr">e.g. "853,86," </param>
        /// <param name="pLastStr">e.g.","</param>
        /// <returns></returns>
        public static string GetStringRemoveLastStr(string pStr, string pLastStr) {
            if (string.IsNullOrEmpty(pStr) || string.IsNullOrEmpty(pLastStr)) {
                return pStr;
            }
            pStr = pStr.Trim();
            if (pStr.EndsWith(pLastStr)) {
                pStr = pStr.Substring(0, pStr.Length - pLastStr.Length);
            }
            return pStr;
        }

        public static void SendMoniterMessage(DualMonDataModel data) {
            return;
            try {
                if (!LoginInfo.wIsCounter) {
                    return;
                }
                NamedPipeClientStream _client = null;
                StreamWriter _writer = null;
                try {
                    _client = new NamedPipeClientStream(CoreMonitorUtil.MonitorPipeName);
                    _client.Connect(100);
                    _writer = new StreamWriter(_client);
                    if (true) {
                        _writer.AutoFlush = true;
                        _writer.WriteLine(SeriaDualMonData(data));
                    }
                } catch (Exception _ex) {
                    //  MessageBox.Show(_ex.Message);
                }
                if (_writer != null) {
                    _writer.Close();
                }
                if (_client != null) {
                    _client.Close();
                }
            } catch (Exception _ex) {
            }
        }

        public static void SendMonitorImageUrl(string pImageUrl) {
            SendMoniterMessage(new Share.Models.DualMonDataModel() { wMsgType = "IMG_URL", wImgURL = pImageUrl, wMsgInfo = LoginInfo.wCompNo.ToString(), wRollsMaryForMoniterKey = SysInfo.RollsMaryForMoniterKey });
        }

        public static void SendCloseMonitor() {
            //if (SysInfo.IsCloseAndReLogin) {
            //    return;
            //}
            SendMoniterMessage(new Share.Models.DualMonDataModel() { wMsgType = "CLOSEMONITOR", wMsgInfo = LoginInfo.wCompNo.ToString(), wRollsMaryForMoniterKey = SysInfo.RollsMaryForMoniterKey });
        }

        private static NamedPipeServerStream __pipeServer = null;
        private static StreamReader __pipeReader = null;

        public static void StartForMoniterMsgServer(Dispatcher dispatcher) {
            Task.Run(() => {
                try {
                    if (!LoginInfo.wIsCounter) {
                        return;
                    }
                    SendMonitorImageUrl(LoginInfo.wImgUrl);
                    if (__pipeServer == null) {
                        __pipeServer = new NamedPipeServerStream(CoreMonitorUtil.RollsmaryPipName, PipeDirection.InOut, 10);
                    }

                    while (true) {
                        __pipeServer.WaitForConnection();
                        __pipeReader = new StreamReader(__pipeServer);
                        // StreamWriter writer = new StreamWriter(server);
                        string strDualMonData = string.Empty;
                        strDualMonData = __pipeReader.ReadLine();
                        //  writer.WriteLine(String.Join("", line.Reverse()));
                        // writer.Flush();
                        if (!string.IsNullOrEmpty(strDualMonData)) {
                            dispatcher.Invoke(
                                   new Action(() => {
                                       DualMonDataModel _agent = new DualMonDataModel();
                                       _agent = ChangeClass(strDualMonData);
                                       //  filePath = AgentInfo.wImgURL;
                                       if (_agent.wMsgType == "IMG_URL") {
                                           //GetPhoto
                                           SendMonitorImageUrl(LoginInfo.wImgUrl);
                                       }
                                   }),
                                   DispatcherPriority.ApplicationIdle);
                        }
                        __pipeServer.Disconnect();
                    }
                } catch (Exception _ex) {
                    //MessageBox.Show(_ex.Message);
                }
            });
        }


        public static void CleanServer() {
            if (__pipeReader != null) {
                __pipeReader.Close();
            }
            if (__pipeServer != null) {
                __pipeServer.Close();
                __pipeServer = null;
            }
        }

        public static string SeriaDualMonData(DualMonDataModel data) {
            XmlSerializer _s = new XmlSerializer(typeof(DualMonDataModel));
            System.IO.StringWriter _w = new System.IO.StringWriter();
            _s.Serialize(_w, data);
            string _rtn = _w.ToString();
            _rtn = _rtn.Replace(System.Environment.NewLine, "");
            return _rtn;
        }

        private static DualMonDataModel ChangeClass(string s) {
            try {
                if (!string.IsNullOrEmpty(s)) {
                    XmlDocument xdoc = new XmlDocument();
                    xdoc.LoadXml(s);
                    XmlNodeReader reader = new XmlNodeReader(xdoc.DocumentElement);
                    XmlSerializer ser = new XmlSerializer(typeof(DualMonDataModel));
                    object obj = ser.Deserialize(reader);
                    return (DualMonDataModel)obj;
                } else {
                    return null;
                }
            } catch (Exception ex) {
                MessageBox.Show(ex.Message);
                return null;
            }
        }

        public static string GetDayFormatByPeriod(string pPeriod) {
            try {
                int _year = int.Parse(pPeriod.Substring(0, 4));
                int _month = int.Parse(pPeriod.Substring(4, 2));
                int _day = DateTime.DaysInMonth(_year, _month);

                DateTime _rtnDate = new DateTime(_year, _month, _day);

                return _rtnDate.ToString("yyyy年MM月dd日");
            } catch (Exception ex) {
                return string.Empty;
            }
        }

        public static bool CheckStringAllDigital(string pData) {
            Regex _reg = new Regex("^[0-9]+$");
            return _reg.IsMatch(pData);
        }

        public static Variable.ENUM_PWD_FORMAT_RESULT Check_PWDFormat(string pPwd) {
            if (!CheckStringAllDigital(pPwd))
                return Variable.ENUM_PWD_FORMAT_RESULT.PWD_NOT_ALL_DIGIT;
            else if (pPwd.Length < 6)
                return Variable.ENUM_PWD_FORMAT_RESULT.PWD_TOO_SHORT;
            else if (pPwd.Length > 10)
                return Variable.ENUM_PWD_FORMAT_RESULT.PWD_TOO_LONG;

            return Variable.ENUM_PWD_FORMAT_RESULT.PWD_OK;
        }

        public static string GetResourceLang(string pKey, string pLang = LangType.zh_TW) {
            string _lang = string.Empty;
            try {
                CultureInfo _culture = new CultureInfo(pLang);
                _lang = RollsMary.Share.Resources.Lang.ResourceManager.GetString(pKey, _culture);
            } catch { }
            _lang = string.IsNullOrEmpty(_lang) ? pKey : _lang;
            return _lang;
        }

        /// <summary>
        ///handle dual monitor 問題,open popup 同 excel 要係 Rollsmary App 同一個 monitor
        /// </summary>
        /// <param name="pProcess"></param>
        /// <param name="pScreen"></param>
        public static void SetPopupOpenInMainMonitor(System.Diagnostics.Process pProcess, System.Windows.Forms.Screen pScreen) {
            var _mainMonitor = pScreen.WorkingArea;
            pProcess.WaitForInputIdle();
            SetWindowPos(pProcess.MainWindowHandle, IntPtr.Zero, _mainMonitor.Left + (int)(_mainMonitor.Width * 0.05), _mainMonitor.Top + (int)(_mainMonitor.Height * 0.05), (int)(_mainMonitor.Width * 0.85), (int)(_mainMonitor.Height * 0.85), 0);

        }

        public static bool IsDueMonitor() {
            bool _isDueMonitor = System.Windows.Forms.Screen.AllScreens.Count() > 1 ? true : false;
            return _isDueMonitor;
        }


        [System.Runtime.InteropServices.DllImport("user32")]
        public static extern Int32 SetWindowPos(IntPtr hwnd,
                  IntPtr hwndInsertAfter,
                  Int32 x,
                  Int32 y,
                  Int32 cx,
                  Int32 cy,
                  Int32 wFlags);


        [System.Runtime.InteropServices.DllImport("user32.dll", SetLastError = true)]
        public static extern bool MoveWindow(IntPtr hWnd, int X, int Y, int nWidth, int nHeight, bool bRepaint);

        [System.Runtime.InteropServices.DllImport("user32.dll", SetLastError = true)]
        public static extern IntPtr SetActiveWindow(IntPtr hWnd);



        #region Client Trace

        public static string GenGuid(string pType) {
            return string.Concat(DateTime.UtcNow.AddHours(8).ToString("yyyyMMddHHmmssfff"), "_", LoginInfo.wCompMainNo.ToString().PadRight(4, '0'), "_", pType);
        }


        public static string GenTraceID() {
            return string.Concat(LoginInfo.wMachineName, "_", GenGuid("TID"));
        }

        public static void NLog_Trace(string pProcessName, string pTraceID, bool pIsRequest = true) {

            string __msg =


             (pIsRequest ? string.Concat("Request----- ") : string.Concat("Response----- ")) +
             string.Concat(" Log Application ID : ", LoginInfo.wLoginGuid) +
             string.Concat(" Log TraceID : ", pTraceID) +
             string.Concat(" Func Name : ", pProcessName) +
             "\r\n";


            // Config not auto load when start
            NLog.LogManager.Configuration = new NLog.Config.XmlLoggingConfiguration(SysInfo.ApplicationPath + "NLog_Trace.config", true);
            NLog.Logger _Log = NLog.LogManager.GetCurrentClassLogger();
            _Log.Fatal(__msg);
        }

        #endregion

        public static string GetVerifyDigits(string pIVR_Pwd, int pDigitCnt, IVRType pIVRType) {
            string _digits = "";

            if (string.IsNullOrEmpty(pIVR_Pwd))
                return _digits;

            Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
            _symCrpt.Salt = Share.Resources.DbLang.wSalt;

            string _pwd = _symCrpt.Aes_Decrypt(pIVR_Pwd);
            List<int> _verifyDigitsLst = new List<int>();


            if (!string.IsNullOrEmpty(_pwd) && (pIVRType == IVRType.CHECKING_PWD || pIVRType == IVRType.RESET_PWD)) {

                Random rnd = new Random(Environment.TickCount + System.Diagnostics.Process.GetCurrentProcess().Id);
                while (_verifyDigitsLst.Count < pDigitCnt) {
                    int flip = rnd.Next(1, _pwd.Count() + 1);

                    if (_verifyDigitsLst.Contains(flip))
                        continue;

                    _verifyDigitsLst.Add(flip);
                }

                _verifyDigitsLst.Sort();

                for (int i = 0; i < pDigitCnt; i++) {
                    _digits = _digits + _verifyDigitsLst[i];
                    if (i + 1 != pDigitCnt) {
                        _digits = _digits + "-";
                    }
                }
                //_digits = string.Format("{0}-{1}-{2}", _pwd.Substring(_verifyDigitsLst[0], 1), _pwd.Substring(_verifyDigitsLst[1], 1), _pwd.Substring(_verifyDigitsLst[2], 1));
            }

            return _digits;
        }

        public static string CountryCodeToLangCode(string pCountryCode) {
            string _rtn = pCountryCode;
            switch (pCountryCode) {
                case "ENG":
                    _rtn = "en-US";
                    break;

                case "CHN":
                    _rtn = "zh-CN";
                    break;

                case "HKG":
                    _rtn = "zh-TW";
                    break;

                case "JPN":
                    _rtn = "jp-JP";
                    break;

                case "KOR":
                    _rtn = "ko-KO";
                    break;

                case "TH":
                    _rtn = "th-TH";
                    break;
            }
            return _rtn;
        }

        public static Stream GetResourceStream(string resourcePath, string resourceName) {
            try {
                string fullResourceName = string.Format("{0}{1}", resourcePath, resourceName);
                Stream result = System.Reflection.Assembly.GetExecutingAssembly().GetManifestResourceStream(fullResourceName);
                if (result != null)
                    return result;
                return System.Reflection.Assembly.GetExecutingAssembly().GetManifestResourceStream(resourceName);
            } catch (Exception _ex) {

                throw;
            }
        }
        public static BitmapImage ConvertBitmapToBitmapImage(System.Drawing.Image source) {
            MemoryStream stream = new MemoryStream();
            source.Save(stream, ImageFormat.Png);
            stream.Position = 0;
            BitmapImage result = new BitmapImage();
            result.BeginInit();
            result.StreamSource = stream;
            result.EndInit();
            return result;
        }
        public static MemoryStream ConvertImageToMemoryStream(System.Drawing.Image img) {
            var ms = new MemoryStream();
            img.Save(ms, ImageFormat.Png);
            return ms;
        }
        public static BitmapImage CreateImage(string pPath, string pFileName) {

            Stream stream = Func.GetResourceStream(pPath, pFileName);

            var bitmap = new BitmapImage();
            bitmap.BeginInit();
            bitmap.StreamSource = stream;
            bitmap.CacheOption = BitmapCacheOption.OnLoad;
            bitmap.EndInit();
            bitmap.Freeze();

            return bitmap;
        }

        public static string[] DecryptAgentQRCode(string qrCode) {
            Share.Helper.SymCryptography _symCrpt = new Share.Helper.SymCryptography(Share.Helper.SymCryptography.ServiceProviderEnum.AES);
            _symCrpt.Salt = Share.Resources.DbLang.wSalt2;
            var _encryptedQRstring = Share.Global.Func.StringToCaseSensitive(qrCode, false, '-').Replace("``a", "").Replace("``z", "").Replace(';', '=');
            string _decryptedQRString = _symCrpt.Decrypt(_encryptedQRstring);
            return _decryptedQRString.Split(new string[] { "||" }, StringSplitOptions.None);
        }

        public static string IOUUpLevelCurrencyAmtToListStrNew(string pCash, decimal pCashChipHKD, string pLangCode) {

            List<MultiCurrAmt> _multiStoreAmountLst = new List<MultiCurrAmt>();
            string _msgStoretttl = "";
            string[] _multiCurrAmt = pCash.Split("||".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
            for (int i = 0; i < _multiCurrAmt.Length; i++) {
                string[] _multiCurrAmtLst = _multiCurrAmt[i].Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
                if (_multiCurrAmtLst[0].Equals("TWD"))
                    continue;
                MultiCurrAmt _multiStoretotalAmount = new MultiCurrAmt();
                _multiStoretotalAmount.wCurrCode = _multiCurrAmtLst[0];
                _multiStoretotalAmount.wAmount = Convert.ToDecimal(_multiCurrAmtLst[1]);
                //if (_multiStoretotalAmount.wAmount != 0) {
                _multiStoreAmountLst.Add(_multiStoretotalAmount);
                //}
            }
            if (_multiStoreAmountLst.Any()) {
                foreach (var _multiStoretotalAmt in _multiStoreAmountLst.OrderBy(o => o.wSeq)) {
                    //if (_multiStoretotalAmt.wCurrCode != "USD") {
                    _msgStoretttl += _multiStoretotalAmt.wCurrCode.ToSMSLvl3Tag() + "：";
                    // 2023-06-09 Osborn fix OP#562
                    switch (pLangCode) {
                        case "zh-TW":
                        case "HKG":
                        case "CHN":
                            _msgStoretttl += formatHKGAmtWithString(_multiStoretotalAmt.wAmount);
                            break;
                        default:
                            _msgStoretttl += formatAmtWithString(_multiStoretotalAmt.wAmount);
                            break;
                    }
                    /*
                    if (pLangCode == "zh-TW") {
                        _msgStoretttl += formatHKGAmtWithString(_multiStoretotalAmt.wAmount);
                    } else {
                        _msgStoretttl += formatAmtWithString(_multiStoretotalAmt.wAmount);
                    }*/
                    _msgStoretttl += Environment.NewLine;
                    //}
                }
            }
            return _msgStoretttl;
        }

        public static string formatHKGAmtWithString(decimal pAmount) {
            if (pAmount >= 100000000) {
                return (pAmount / 100000000).ToString("#,##0.########") + "<wtxtOneHundM>";
            } else {
                return (pAmount / 10000).ToString("#,##0.####") + "<wtxtTenK>";
            }
        }

        public static string formatAmtWithString(decimal pAmount) {
            if (pAmount >= 1000000000) {
                return (pAmount / 1000000000).ToString("#,##0.#########") + "<wtxtBillion>";
            } else {
                return (pAmount / 1000000).ToString("#,##0.######") + "<wtxtMil>";
            }
        }
    }
}
