using System;
using System.Collections.Generic;
using System.Threading;
using System.Reflection;
using System.Reflection.Emit;
using System.Data;
using System.Globalization;
using RollsMary.Share.Global.Constants;

namespace ToolsBox.Util {

    public static class Func {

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

                foreach (DataRow row in table.AsEnumerable()) {
                    T obj = new T();

                    foreach (var prop in obj.GetType().GetProperties()) {
                        try {
                            if (!row.Table.Columns.Contains(prop.Name))
                                continue;

                            PropertyInfo propertyInfo = obj.GetType().GetProperty(prop.Name);

                            Type _t = Nullable.GetUnderlyingType(propertyInfo.PropertyType) ?? propertyInfo.PropertyType;

                            object _safeValue = (row[prop.Name] == DBNull.Value) ? null : Convert.ChangeType(row[prop.Name], _t);

                            propertyInfo.SetValue(obj, _safeValue, null);
                        }
                        catch {
                            continue;
                        }
                    }

                    list.Add(obj);
                }

                return list;
            }
            catch {
                return null;
            }
        }

        public static decimal GetValueByBase(decimal? pValue, int pBase = 10000) {
            decimal _result = (pValue ?? 0) / pBase;
            return _result;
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
            string _rtn = "";
            pNumFormat = string.IsNullOrEmpty(pNumFormat) ?ConstantString.STR_AMT_FORMAT: pNumFormat;
            string _amtUnit = "";
            if (pNeedAmtUnit == 'Y') {
                _amtUnit = (pWrittenLang == "HKG" || pWrittenLang == "CHN") ? "<wtxtTenK>" : " " + "<wtxtMil>";
                if (pAmt >= 10000) {
                    _amtUnit = (pWrittenLang == "HKG" || pWrittenLang == "CHN") ? "<wtxtOneHundM>" : " " + "<wtxtBillion>";
                }
            }

            if (pWrittenLang == "HKG" || pWrittenLang == "CHN") {
                if (pAmt >= 10000) {
                    _rtn = ((Convert10kToMil(pAmt, pWrittenLang)) / 10000).ToString(pNumFormat) + _amtUnit;
                }
                else {
                    _rtn = Convert10kToMil(pAmt, pWrittenLang).ToString(pNumFormat) + _amtUnit;
                }

            }
            else {
                if (pAmt >= 10000) {
                    _rtn = " " + (Convert10kToMil(pAmt, pWrittenLang) / 1000).ToString(pNumFormat) + _amtUnit;
                }
                else {
                    _rtn = " " + Convert10kToMil(pAmt, pWrittenLang).ToString(pNumFormat) + _amtUnit;
                }
            }

            return _rtn;
        }

        /// <summary>
        /// This function is copied from Rollex
        /// </summary>
        /// <param name="pAmt"></param>
        /// <param name="pWrittenLang"></param>
        /// <returns></returns>
        public static decimal Convert10kToMil(decimal pAmt, string pWrittenLang) {
            /* usage    amt            the number to be converted;
             *          writtenLang    the langCode this sms is used;
             */
            if (pWrittenLang != "HKG" && pWrittenLang != "CHN") {
               return (decimal)pAmt / 100;
            }
            else
                return pAmt;
        }

        public static string ConvertDateFormat(DateTime _date, string _format, string _isUCTCode) {
            string _utcCode = "";
            if (_isUCTCode == "Y") {
                _utcCode = " " + DateTime.Now.ToString("\"UTC\"z");
            }

            return ((DateTime)DateTimeToLocal(_date, null, null, null)).ToString(_format) + _utcCode;
        }

        public static DateTime DateTimeToLocal(object value, Type targetType, object parameter, CultureInfo culture) {            
            if (((DateTime)value) == DateTime.MinValue) return DateTime.MinValue;

            DateTime _utcData = ((DateTime)value).AddHours(-8);
            DateTime _utcDateTime = new DateTime(_utcData.Year, _utcData.Month, _utcData.Day, _utcData.Hour, _utcData.Minute, _utcData.Second, _utcData.Millisecond, DateTimeKind.Utc);
            return TimeZoneInfo.ConvertTime(_utcDateTime, TimeZoneInfo.Local);
        }
    }
}