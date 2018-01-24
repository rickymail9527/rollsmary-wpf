using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Linq.Expressions;
using System.Reflection;
using System.Text;
using System.Text.RegularExpressions;
using System.Web;

namespace RollsMary.WebAPI.OpWS.Helpers {
    public static class TableParserExtensions {
        public static string ToStringTable<T>(this IEnumerable<T> values, string[] columnHeaders, params Func<T, object>[] valueSelectors) {
            return ToStringTable(values.ToArray(), columnHeaders, valueSelectors);
        }

        public static string ToStringTable<T>(this T[] values, string[] columnHeaders, params Func<T, object>[] valueSelectors) {
            Debug.Assert(columnHeaders.Length == valueSelectors.Length);

            var arrValues = new string[values.Length + 1, valueSelectors.Length];

            // Fill headers
            for (int colIndex = 0; colIndex < arrValues.GetLength(1); colIndex++) {
                arrValues[0, colIndex] = (new AcsLang()).Get(columnHeaders[colIndex], new System.Globalization.CultureInfo("zh-TW"));//columnHeaders[colIndex];
            }

            // Fill table rows
            for (int rowIndex = 1; rowIndex < arrValues.GetLength(0); rowIndex++) {
                for (int colIndex = 0; colIndex < arrValues.GetLength(1); colIndex++) {
                    object value = valueSelectors[colIndex].Invoke(values[rowIndex - 1]);

                    arrValues[rowIndex, colIndex] = value != null ? value.ToString() : "   - ";
                }
            }

            return ToStringTable(arrValues);
        }

        public static int CountChineseString(string pData) {
            //Regex regex = new Regex("[\u4e00-\u9fa5] +", RegexOptions.Compiled);
            //int nLength = pData.Length;
            //for (int i = 0; i < pData.Length; i++) {
            //    if (regex.IsMatch(pData.Substring(i, 1))) {
            //        nLength++;
            //    }
            //}
            return Regex.Matches(pData, @"[\u4e00-\u9fa5]").Count;
        }

        public static string ToStringTable(this string[,] arrValues) {
            int[] maxColumnsWidth = GetMaxColumnsWidth(arrValues);
            // var headerSpliter = new string('-', maxColumnsWidth.Sum(i => i + 3) - 1);

            var _sb = new StringBuilder();
            List<int> _headerChineseCntList = new List<int>();

            for (int rowIndex = 0; rowIndex < arrValues.GetLength(0); rowIndex++) {
                for (int colIndex = 0; colIndex < arrValues.GetLength(1); colIndex++) {
                    // Print cell
                    string cell = arrValues[rowIndex, colIndex];
                    string _currStr = cell.Replace("<numeric>", "");

                    if (rowIndex == 0) {
                        _headerChineseCntList.Add(CountChineseString(_currStr));
                        if (cell.Contains("<numeric>"))
                            cell = _currStr.PadLeft(maxColumnsWidth[colIndex]);
                        else
                            cell = cell.PadRight(maxColumnsWidth[colIndex]);
                    } else {
                        int _chineseOffset = (int)Math.Ceiling(((float)((_headerChineseCntList.Count() > colIndex ? _headerChineseCntList[colIndex] : 0) - CountChineseString(_currStr))) / 2);
                        if (_chineseOffset < 0)
                            _chineseOffset = 0;

                        if (cell.Contains("<numeric>"))
                            cell = _chineseOffset > 0 ? (_currStr.PadLeft(maxColumnsWidth[colIndex] + _chineseOffset - 1) + " ") : "";
                        else
                            cell = cell.PadRight(maxColumnsWidth[colIndex] + _chineseOffset);
                    }

                    //sb.Append(" | ");
                    _sb.Append(cell);
                }

                // Print end of line
                //sb.Append(" | ");
                _sb.AppendLine();

                // Print splitter
                if (rowIndex == 0) {
                    //sb.AppendFormat(" |{0}| ", headerSpliter);
                    //sb.AppendLine();
                }
            }

            return _sb.ToString();
        }

        private static int[] GetMaxColumnsWidth(string[,] arrValues) {
            var maxColumnsWidth = new int[arrValues.GetLength(1)];
            for (int colIndex = 0; colIndex < arrValues.GetLength(1); colIndex++) {
                for (int rowIndex = 0; rowIndex < arrValues.GetLength(0); rowIndex++) {
                    int newLength = arrValues[rowIndex, colIndex].Replace("<numeric>", "").Length;
                    int oldLength = maxColumnsWidth[colIndex];

                    if (newLength > oldLength) {
                        maxColumnsWidth[colIndex] = newLength;
                    }
                }
            }

            return maxColumnsWidth;
        }

        public static string ToStringTable<T>(this IEnumerable<T> values, params Expression<Func<T, object>>[] valueSelectors) {
            var headers = valueSelectors.Select(func => GetProperty(func).Name).ToArray();
            var selectors = valueSelectors.Select(exp => exp.Compile()).ToArray();
            return ToStringTable(values, headers, selectors);
        }

        private static PropertyInfo GetProperty<T>(Expression<Func<T, object>> expresstion) {
            if (expresstion.Body is UnaryExpression) {
                if ((expresstion.Body as UnaryExpression).Operand is MemberExpression) {
                    return ((expresstion.Body as UnaryExpression).Operand as MemberExpression).Member as PropertyInfo;
                }
            }

            if ((expresstion.Body is MemberExpression)) {
                return (expresstion.Body as MemberExpression).Member as PropertyInfo;
            }
            return null;
        }
    }
}