using AcsFabric.Data.Attributes;
using Microsoft.SqlServer.Server;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Xml;
using System.Xml.Serialization;

namespace AcsFabric.Data.Helper {

    public static class Transform {

        public static XmlDocument ToXML<T>(List<T> pList, string pRootName = "DataSet", string pElementName = "Record") where T : class {
            T _t = (T)Activator.CreateInstance(typeof(T));
            var _tp = from ps in _t.GetType().GetProperties()
                      where ps.CanWrite
                      select ps;

            // string _xrecTemplate = "{0}=\"{1}\"";

            XmlDocument _xdoc = new XmlDocument();
            XmlNode _rootNode = _xdoc.CreateElement(pRootName);
            _xdoc.AppendChild(_rootNode);
            try {
                foreach (var _rec in pList) {
                    XmlNode _recNode = _xdoc.CreateElement(pElementName);
                    foreach (var _fld in _tp) {
                        if ((_fld.GetValue(_rec, null) != null && GetTypeName(_fld.PropertyType) != "char") || (_fld.GetValue(_rec, null) != null && _fld.GetValue(_rec, null).ToString() != "\0" && GetTypeName(_fld.PropertyType) == "char")) {
                            XmlAttribute _attribute = _xdoc.CreateAttribute(_fld.Name);
                            if (_fld.GetValue(_rec, null) is DateTime)
                                _attribute.Value = ((DateTime)_fld.GetValue(_rec, null)).ToString("yyyy-MM-dd HH:mm:ss.ffffff");
                            else if (_fld.GetValue(_rec, null) is Byte[])
                                _attribute.Value = (_fld.GetValue(_rec, null) as Byte[] == null) ? null : Convert.ToBase64String(_fld.GetValue(_rec, null) as Byte[]);
                            else
                                _attribute.Value = _fld.GetValue(_rec, null).ToString();
                            _recNode.Attributes.Append(_attribute);
                        }
                    }
                    _rootNode.AppendChild(_recNode);
                }
                System.Diagnostics.Debug.WriteLine(_xdoc.InnerXml);
                return _xdoc;
            } catch (Exception ex) {
                throw ex;
            }
        }

        /// <summary>
        /// 可以將Dictionary<string, object>轉為Xml, e.g.將Lang偉入Sp <DataSet><Record key1=\"value1\" key2=\"value2\" /></DataSet>
        /// </summary>
        /// <param name="pDic"></param>
        /// <param name="pRootName"></param>
        /// <param name="pElementName"></param>
        /// <returns></returns>
        public static XmlDocument ToXML(Dictionary<string, object> pDic, string pRootName = "DataSet", string pElementName = "Record") {

            XmlDocument _xdoc = new XmlDocument();
            XmlNode _rootNode = _xdoc.CreateElement(pRootName);
            _xdoc.AppendChild(_rootNode);
            try {

                XmlNode _recNode = _xdoc.CreateElement(pElementName);
                foreach (var _rec in pDic) {

                    XmlAttribute _attribute = _xdoc.CreateAttribute(_rec.Key);
                    if (_rec.Value == null) {
                        _attribute.Value = null;
                    } else if (_rec.Value is DateTime) {
                        int val = 0;
                        Int32.TryParse(_rec.Value.ToString(), out val);
                        _attribute.Value = ((DateTime)_rec.Value).ToString("yyyy-MM-dd HH:mm:ss.ffffff");
                    } else {
                        _attribute.Value = _rec.Value.ToString();
                    }

                    _recNode.Attributes.Append(_attribute);


                }
                _rootNode.AppendChild(_recNode);

                return _xdoc;
            } catch (Exception ex) {
                throw ex;
            }
        }

        /// <summary>     
        /// XElement转换为XmlElement     
        /// </summary>     
        public static XmlElement ToXmlElement(System.Xml.Linq.XElement xElement) {
            if (xElement == null) return null;

            XmlElement xmlElement = null;
            XmlReader xmlReader = null;
            try {
                xmlReader = xElement.CreateReader();
                var doc = new XmlDocument();
                xmlElement = doc.ReadNode(xElement.CreateReader()) as XmlElement;
            } catch {
            } finally {
                if (xmlReader != null) xmlReader.Close();
            }

            return xmlElement;
        }

        public static T ConvertXmlStringToObject<T>(string pXmlString, string pRootName = "DataSet", string pElementName = "Record") {
            T pClassObject;
            XmlRootAttribute xRoot = new XmlRootAttribute();
            xRoot.ElementName = pElementName;
            xRoot.IsNullable = true;
            XmlSerializer xmlSerializer = new XmlSerializer(typeof(T), xRoot);
            using (StringReader stringReader = new StringReader(pXmlString)) {
                pClassObject = (T)xmlSerializer.Deserialize(stringReader);
            }
            return pClassObject;
        }
        /// <summary>
        /// Convert from one type to another
        /// </summary>
        /// <typeparam name="S">Source type</typeparam>
        /// <typeparam name="T">Target type</typeparam>
        /// <param name="pSource">Data source</param>
        /// <returns>Target typed object</returns>
        public static T Map<S, T>(S pSource)
            where S : class
            where T : class {
            AutoMapper.Mapper.CreateMap<S, T>();
            T _result = AutoMapper.Mapper.Map<S, T>(pSource);
            return _result;
        }

        public static List<T> ToList<T>(Dictionary<string, string> pDict, bool pForQuery) where T : new() {
            List<T> _list = new List<T>();
            string fieldName = "";
            try {
                var obj = new T();
                foreach (var rec in pDict) {
                    foreach (PropertyDescriptor pi in TypeDescriptor.GetProperties(obj))
                    //foreach (var pi in obj.GetType().GetProperties())
                    {
                        fieldName = pi.Attributes.OfType<ColumnDesc>().First().ColumnName;
                        var fieldType = pi.Attributes.OfType<ColumnDesc>().First().SqlType;
                        //fieldName = ((ColumnMapping)pi.GetCustomAttributes(typeof(ColumnMapping), false)[0]).ColumnName;
                        //var fieldType = ((ColumnMapping)pi.GetCustomAttributes(typeof(ColumnMapping), false)[0]).SqlType;
                        var propType = GetTypeName(pi.PropertyType);
                        if (pi.Name.Equals(rec.Key, StringComparison.InvariantCultureIgnoreCase)) {
                            if (fieldType == SqlDbType.DateTime && propType == "string") {
                                pi.SetValue(obj, System.Convert.ToDateTime(rec.Value).ToString("yyyy-MM-dd hh:mm:ss.ffffff"));
                            } else if (fieldType == SqlDbType.VarChar || fieldType == SqlDbType.NVarChar || fieldType == SqlDbType.Char || fieldType == SqlDbType.NChar) {
                                pi.SetValue(obj, rec.Value);
                            } else if (fieldType == SqlDbType.Int) {
                                int val = 0;
                                Int32.TryParse(rec.Value, out val);
                                pi.SetValue(obj, val);
                            } else if (fieldType == SqlDbType.NChar) {
                            }
                            break;
                        }
                    }
                }
                _list.Add(obj);
                return _list;
            } catch (Exception ex) {
                throw new Exception(ex.Message + "\r\n error column: " + fieldName);
            }
        }

        public static List<T> ToList<T>(DataTable dtSource) where T : new() {
            var returnList = new List<T>();
            string fieldName = "";
            if (dtSource == null) {
                return null;
            }
            try {
                for (var i = 0; i <= dtSource.Rows.Count - 1; i++) {
                    var obj = new T();
                    for (var j = 0; j <= dtSource.Columns.Count - 1; j++) {
                        var col = (DataColumn)dtSource.Columns[j];
                        foreach (PropertyDescriptor pi in TypeDescriptor.GetProperties(obj))
                        //foreach (var pi in obj.GetType().GetProperties())
                        {
                            fieldName = pi.Attributes.OfType<ColumnDesc>().First().ColumnName;
                            var fieldType = pi.Attributes.OfType<ColumnDesc>().First().SqlType;
                            //fieldName = ((ColumnMapping)pi.GetCustomAttributes(typeof(ColumnMapping), false)[0]).ColumnName;
                            //var fieldType = ((ColumnMapping)pi.GetCustomAttributes(typeof(ColumnMapping), false)[0]).SqlType;
                            var propType = GetTypeName(pi.PropertyType);
                            if (fieldName.ToLower() == col.ColumnName.ToLower()) {
                                if (fieldType == SqlDbType.DateTime && propType == "string") {
                                    if (!dtSource.Rows[i].IsNull(j))
                                        pi.SetValue(obj, System.Convert.ToDateTime(dtSource.Rows[i][j]).ToString("yyyy-MM-dd hh:mm:ss.ffffff"));
                                } else {
                                    if (!dtSource.Rows[i].IsNull(j))
                                        pi.SetValue(obj, dtSource.Rows[i][j]);
                                }
                                break;
                            }
                        }
                    }
                    returnList.Add(obj);
                }
            } catch (Exception ex) {
                throw new Exception(ex.Message + "\r\n error column: " + fieldName);
            }

            return returnList;
        }

        private static string DayEnd(string pValue) {
            DateTime dte;
            DateTime.TryParse(pValue, out dte);
            return dte.ToString("yyyy-MM-dd") + " 23:59:59";
        }

        private static void SetStringByName<T>(T pModel, string pName, string pValue) where T : new() {
            foreach (var item in pModel.GetType().GetProperties()) {
                if (item.Name.ToLower() == pName.ToLower()) {
                    item.SetValue(pModel, pValue, null);
                    break;
                }
            }
        }

        public static List<SqlDataRecord> ToSqlDataRecordList<T>(List<T> pRows, SqlMetaData[] pMetaData) where T : class {
            List<SqlDataRecord> _rows = new List<SqlDataRecord>();
            foreach (var _row in pRows) {
                _rows.Add(ToSqlDataRecord<T>(_row, pMetaData));
            }
            return _rows;
        }

        public static List<SqlDataRecord> ToSqlDataRecordList<T>(T pRow, SqlMetaData[] pMetaData) where T : class {
            List<SqlDataRecord> _rows = new List<SqlDataRecord>();
            _rows.Add(ToSqlDataRecord<T>(pRow, pMetaData));
            return _rows;
        }

        public static T ToEntityRecord<T>(RecordBase pRec) where T : new() {
            T _out = new T();
            //int _pos = -1; object _value;

            var _props = from p in _out.GetType().GetProperties()
                         select p;
            /*
            foreach (var _item in _props)
            {
                try
                {
                    _value = pRec["test"];
                }
                catch (IndexOutOfRangeException)
                {
                    Debug.WriteLine("ToSqlDataRecord Column not found: " + _item.Name);
                    goto NextItem;
                }
                if (_value == null)
                {
                    _rec.SetDBNull(_pos);
                }
                else if (!pMetaData[_pos].UseServerDefault)
                {
                    switch (pMetaData[_pos].SqlDbType)
                    {
                        case SqlDbType.VarChar:
                        case SqlDbType.NVarChar:
                        case SqlDbType.Char:
                        case SqlDbType.NChar:
                        case SqlDbType.Text:
                        case SqlDbType.NText:
                            _rec.SetString(_pos, (string)_value);
                            break;

                        case SqlDbType.BigInt:
                            _rec.SetInt64(_pos, Convert.ToInt64(_value));
                            break;

                        case SqlDbType.Decimal:
                            _rec.SetDecimal(_pos, (decimal)_value);
                            break;

                        case SqlDbType.Float:
                        case SqlDbType.Real:
                            _rec.SetFloat(_pos, (float)_value);
                            break;

                        case SqlDbType.Int:
                            _rec.SetInt32(_pos, (Int32)_value);
                            break;

                        case SqlDbType.DateTime:
                        case SqlDbType.SmallDateTime:
                        case SqlDbType.DateTime2:
                        case SqlDbType.Time:
                            _rec.SetDateTime(_pos, (DateTime)_value);
                            break;

                        case SqlDbType.Money:
                        case SqlDbType.SmallMoney:
                            _rec.SetSqlMoney(_pos, (System.Data.SqlTypes.SqlMoney)_value);
                            break;

                        case SqlDbType.SmallInt:
                            _rec.SetInt16(_pos, (Int16)_value);
                            break;

                        case SqlDbType.Xml:
                            _rec.SetSqlXml(_pos, (System.Data.SqlTypes.SqlXml)_value);
                            break;

                        default:
                            throw (new Exception("ToSqlDataRecord<T>: sqltype not convert by utility"));
                    }
                }
            NextItem:
                _pos = -1;
            }
            return _rec;
            */
            return _out;
        }

        public static SqlDataRecord ToSqlDataRecord<T>(T pRow, SqlMetaData[] pMetaData) where T : class {
            string _currItem = "";
            int _pos = -1; object _value;
            SqlDataRecord _rec = new SqlDataRecord(pMetaData);

            var _props = from p in pRow.GetType().GetProperties()
                         from m in pMetaData
                         where p.Name == m.Name
                         select p;

            try {
                foreach (var _item in _props) {
                    try {
                        _currItem = _item.Name;
                        _pos = _rec.GetOrdinal(_item.Name);
                        _value = _item.GetValue(pRow, null);
                    } catch (IndexOutOfRangeException) {
                        Debug.WriteLine("ToSqlDataRecord Column not found: " + _item.Name);
                        goto NextItem;
                    }
                    if (_value == null) {
                        _rec.SetDBNull(_pos);
                    } else if (!pMetaData[_pos].UseServerDefault) {
                        switch (pMetaData[_pos].SqlDbType) {
                            case SqlDbType.VarChar:
                            case SqlDbType.NVarChar:
                            case SqlDbType.Char:
                            case SqlDbType.NChar:
                            case SqlDbType.Text:
                            case SqlDbType.NText:
                                _rec.SetString(_pos, (string)_value);
                                break;

                            case SqlDbType.BigInt:
                                _rec.SetInt64(_pos, Convert.ToInt64(_value));
                                break;

                            case SqlDbType.Decimal:
                                _rec.SetDecimal(_pos, Convert.ToDecimal(_value));
                                break;

                            case SqlDbType.Float:
                            case SqlDbType.Real:
                                _rec.SetDouble(_pos, Convert.ToDouble(_value));
                                break;

                            case SqlDbType.Int:
                                _rec.SetInt32(_pos, Convert.ToInt32(_value));
                                break;

                            case SqlDbType.DateTime:
                            case SqlDbType.SmallDateTime:
                            case SqlDbType.DateTime2:
                            case SqlDbType.Time:
                                _rec.SetDateTime(_pos, Convert.ToDateTime(_value));
                                break;

                            case SqlDbType.Money:
                            case SqlDbType.SmallMoney:
                                _rec.SetSqlMoney(_pos, (System.Data.SqlTypes.SqlMoney)_value);
                                break;

                            case SqlDbType.SmallInt:
                                _rec.SetInt16(_pos, (Int16)_value);
                                break;

                            case SqlDbType.Xml:
                                _rec.SetSqlXml(_pos, (System.Data.SqlTypes.SqlXml)_value);
                                break;

                            default:
                                throw (new Exception("ToSqlDataRecord<T>: sqltype not convert by utility"));
                        }
                    }
                    NextItem:
                    _pos = -1;
                }
                return _rec;
            } catch (Exception ex) {
                throw new Exception(ex.Message + "\r\n" + _currItem);
            }
        }

        /// <summary>
        /// INCOMPLETE DO NOT USE
        /// </summary>
        public static List<SqlDataRecord> ToSqlUdtt<T>(T pRow) where T : class {
            List<SqlDataRecord> _sqlRecs = new List<SqlDataRecord>();
            object _val;
            var _props = from ps in pRow.GetType().GetProperties()
                         where ps.CanWrite
                         select ps;

            SqlMetaData _sqlMeta;
            List<SqlMetaData> _sqlMetas = new List<SqlMetaData>();

            foreach (var _p in _props) {
                string _name = _p.Name;
                string _type = GetTypeName(_p.PropertyType);
                bool _canWrite = _p.CanWrite;

                if (_name.ToLower() == "rowid") {
                    _sqlMeta = new SqlMetaData(_name, SqlDbType.BigInt, true, false, SortOrder.Unspecified, -1);
                } else if (_type.ToLower() == "string") {
                    _sqlMeta = new SqlMetaData(_name, SqlDbType.NVarChar, 255);
                } else if (_type.ToLower() == "decimal" || _type.ToLower() == "float") {
                    _sqlMeta = new SqlMetaData(_name, SqlDbType.Float);
                } else {
                    _sqlMeta = new SqlMetaData(_name, SqlDbType.Variant);
                }
                _sqlMetas.Add(_sqlMeta);
            }

            SqlDataRecord _rec = new SqlDataRecord(_sqlMetas.ToArray());
            int _pos = 1;
            foreach (var _p in _props) {
                if (_p.CanWrite) {
                    _val = _p.GetValue(pRow, null);
                    _rec.SetValue(_pos, _val);
                }
                _pos++;
            }
            _sqlRecs.Add(_rec);
            return _sqlRecs;
        }

        public static List<SqlDataRecord> ToSQLDataRecord<T>(List<T> plist) where T : class {
            T xt = (T)Activator.CreateInstance(typeof(T));
            int fc = xt.GetType().GetMembers().Count();
            int fldpos; // fld position
            object val;
            List<object> pv = new List<object>();
            List<SqlDataRecord> sqlRecs = new List<SqlDataRecord>();
            SqlDataRecord sqlRec; SqlMetaData sqlMD; ColumnDesc colMap;
            List<SqlMetaData> sqlMDs = new List<SqlMetaData>();

            var _props = from ps in xt.GetType().GetProperties()
                         where ps.CanWrite
                         orderby ((ColumnDesc)ps.GetCustomAttributes(typeof(ColumnDesc), false)[0]).Position
                         select ps;

            string fldNm; SqlDbType fldType; int fldLen, fldPrec, fldScale; bool fldIsIdentity, fldPersistData;
            try {
                // Setup SqlDataRecord structure
                foreach (var _prop in _props) {
                    colMap = ((ColumnDesc)_prop.GetCustomAttributes(typeof(ColumnDesc), false)[0]);
                    // Use attribute value by default
                    fldNm = colMap.ColumnName;
                    fldType = colMap.SqlType;
                    fldLen = colMap.Length;
                    fldPrec = colMap.Precision;
                    fldScale = colMap.Scale;
                    fldIsIdentity = colMap.IsIdentity;
                    fldPersistData = colMap.DisplayOnly;
                    if (fldPersistData && _prop.CanWrite) {
                        // set default value if no attribue is define
                        fldNm = fldNm == "" ? _prop.Name : fldNm;
                        fldLen = fldLen == 0 ? 255 : fldLen;
                        fldType = fldType != SqlDbType.Variant ? fldType : GetTypeName(_prop);
                        if (fldIsIdentity) {
                            sqlMD = new SqlMetaData(fldNm, SqlDbType.Int, true, false, SortOrder.Unspecified, -1);
                        } else if (fldType == SqlDbType.Char || fldType == SqlDbType.VarChar || fldType == SqlDbType.NChar || fldType == SqlDbType.NVarChar) {
                            sqlMD = new SqlMetaData(fldNm, fldType, fldLen);
                        } else if (fldType == SqlDbType.Decimal) {
                            sqlMD = new SqlMetaData(fldNm, fldType, System.Convert.ToByte(fldPrec), System.Convert.ToByte(fldScale));
                        } else {
                            sqlMD = new SqlMetaData(fldNm, fldType);
                        }
                        sqlMDs.Add(sqlMD);
                    }
                }

                // Assign values to SqlDataRecord
                foreach (var rec in plist) {
                    sqlRec = new SqlDataRecord(sqlMDs.ToArray());
                    fldpos = 0;
                    foreach (var fld in _props) {
                        colMap = ((ColumnDesc)fld.GetCustomAttributes(typeof(ColumnDesc), false)[0]);
                        if (colMap.DisplayOnly) {
                            val = fld.GetValue(rec, null);

                            if (val == null) {
                                sqlRec.SetDBNull(fldpos);
                            } else if (GetTypeName(sqlRec.GetFieldType(fldpos)) == "datetime" && GetTypeName(fld.PropertyType) == "string") {
                                if (val.ToString().Trim() == "")
                                    sqlRec.SetDBNull(fldpos);
                                else
                                    sqlRec.SetDateTime(fldpos, System.Convert.ToDateTime(val));
                            } else if (fld.Name.ToLower() != "recordnum") {
                                switch (GetTypeName(fld.PropertyType)) {
                                    case "string":
                                        sqlRec.SetValue(fldpos, System.Convert.ToString(val));
                                        break;

                                    case "int16":
                                        sqlRec.SetValue(fldpos, System.Convert.ToInt16(val));
                                        break;

                                    case "int32":
                                        sqlRec.SetValue(fldpos, System.Convert.ToInt32(val));
                                        break;

                                    case "int64":
                                        sqlRec.SetValue(fldpos, System.Convert.ToInt64(val));
                                        break;

                                    case "double":
                                        sqlRec.SetValue(fldpos, System.Convert.ToDouble(val));
                                        break;

                                    case "decimal":
                                        sqlRec.SetDecimal(fldpos, System.Convert.ToDecimal(val));
                                        break;

                                    case "single":
                                        sqlRec.SetValue(fldpos, System.Convert.ToDouble(val));
                                        break;

                                    case "datetime":
                                        sqlRec.SetValue(fldpos, System.Convert.ToDateTime(val));
                                        break;

                                    case "guid":
                                        sqlRec.SetGuid(fldpos, System.Guid.Parse(val.ToString()));
                                        break;

                                    default:
                                        throw new Exception(string.Format("Cannot convert field: {0}", fld.Name));
                                }
                            }
                            fldpos++;
                        }
                    }
                    sqlRecs.Add(sqlRec);
                }
                return sqlRecs;
            } catch (Exception ex) {
                // Logger.Write(ex);
                throw ex;
            }
        }

        private static void convertX() {
            object _val = ""; int _pos = 0;
            List<SqlDataRecord> sqlRecs = new List<SqlDataRecord>();
            SqlDataRecord sqlRec = new SqlDataRecord();
            sqlRec.SetValue(_pos, ParseX(_val, SqlDbType.DateTime));
        }

        public static object ParseX(object _o, SqlDbType _dbtype) {
            return null;
        }

        private static SqlDbType GetTypeName(System.Reflection.PropertyInfo tp) {
            SqlDbType fldType;
            switch (tp.PropertyType.Name.ToLower()) {
                case "string":
                    fldType = SqlDbType.NVarChar;
                    break;

                case "int16":
                    fldType = SqlDbType.SmallInt;
                    break;

                case "int32":
                case "int64":
                    fldType = SqlDbType.Int;
                    break;

                case "double":
                case "single":
                    fldType = SqlDbType.Float;
                    break;

                case "decimal":
                    fldType = SqlDbType.Decimal;
                    break;

                case "datetime":
                    fldType = SqlDbType.DateTime;
                    break;

                case "guid":
                    fldType = SqlDbType.UniqueIdentifier;
                    break;

                default:
                    string msg = string.Format("Data type not define : {0}", tp.PropertyType.FullName);
                    throw new Exception(msg);
            }
            return fldType;
        }

        public static Type ToClrType(SqlDbType sqlType) {
            switch (sqlType) {
                case SqlDbType.BigInt:
                    return typeof(long?);

                case SqlDbType.Binary:
                case SqlDbType.Image:
                case SqlDbType.Timestamp:
                case SqlDbType.VarBinary:
                    return typeof(byte[]);

                case SqlDbType.Bit:
                    return typeof(bool?);

                case SqlDbType.Char:
                case SqlDbType.NChar:
                case SqlDbType.NText:
                case SqlDbType.NVarChar:
                case SqlDbType.Text:
                case SqlDbType.VarChar:
                case SqlDbType.Xml:
                    return typeof(string);

                case SqlDbType.DateTime:
                case SqlDbType.SmallDateTime:
                case SqlDbType.Date:
                case SqlDbType.Time:
                case SqlDbType.DateTime2:
                    return typeof(DateTime?);

                case SqlDbType.Decimal:
                case SqlDbType.Money:
                case SqlDbType.SmallMoney:
                    return typeof(decimal?);

                case SqlDbType.Float:
                    return typeof(double?);

                case SqlDbType.Int:
                    return typeof(int?);

                case SqlDbType.Real:
                    return typeof(float?);

                case SqlDbType.UniqueIdentifier:
                    return typeof(Guid?);

                case SqlDbType.SmallInt:
                    return typeof(short?);

                case SqlDbType.TinyInt:
                    return typeof(byte?);

                case SqlDbType.Variant:
                case SqlDbType.Udt:
                    return typeof(object);

                case SqlDbType.Structured:
                    return typeof(DataTable);

                case SqlDbType.DateTimeOffset:
                    return typeof(DateTimeOffset?);

                default:
                    throw new ArgumentOutOfRangeException("sqlType");
            }
        }

        public static string GetTypeName(Type pType) {
            if (Nullable.GetUnderlyingType(pType) != null) {
                return Nullable.GetUnderlyingType(pType).Name.ToLower();
            } else {
                return pType.Name.ToLower();
            }
        }

        public static double ToUnixUtc(this DateTime pDatetime) {
            TimeSpan ts = (pDatetime.ToUniversalTime() - new DateTime(1970, 1, 1, 0, 0, 0));
            double unixTime = ts.TotalSeconds;
            return unixTime;
        }

        private static void SQLTypes(SqlDbType t) {
            switch (t) {
                case SqlDbType.NChar:
                    break;

                case SqlDbType.NText:
                    break;

                case SqlDbType.NVarChar:
                    break;

                case SqlDbType.VarChar:
                    break;

                case SqlDbType.Text:
                    break;

                case SqlDbType.BigInt:
                    break;

                case SqlDbType.TinyInt:
                    break;

                case SqlDbType.Int:
                    break;

                case SqlDbType.SmallInt:
                    break;

                case SqlDbType.Bit:
                    break;

                case SqlDbType.Char:
                    break;

                case SqlDbType.Date:
                    break;

                case SqlDbType.DateTime:
                    break;

                case SqlDbType.DateTime2:
                    break;

                case SqlDbType.SmallDateTime:
                    break;

                case SqlDbType.Time:
                    break;

                case SqlDbType.Decimal:
                    break;

                case SqlDbType.Float:
                    break;

                case SqlDbType.Money:
                    break;

                case SqlDbType.Real:
                    break;

                case SqlDbType.SmallMoney:
                    break;

                case SqlDbType.UniqueIdentifier:
                    break;

                default:
                    break;
                    /*
                    case SqlDbType.DateTimeOffset:
                        break;

                    case SqlDbType.Binary:
                        break;

                    case SqlDbType.Image:
                        break;

                    case SqlDbType.Structured:
                        break;

                    case SqlDbType.Timestamp:
                        break;

                    case SqlDbType.VarBinary:
                        break;

                    case SqlDbType.Udt:
                        break;

                    case SqlDbType.Variant:
                        break;

                    case SqlDbType.Xml:
                        break;
                    */
            }
        }

        public static double ToDouble(this object pValue) {
            double d = 0;
            double.TryParse(pValue.ToString(), out d);
            return d;
        }

        public static void ActionsAndFunc() {
            Action<string, SqlDbType> ToType = (x, y) => Console.WriteLine(x);

            Func<String, DateTime> ToDate = (x) => DateTime.Parse(x);
        }

        public static bool IsNewRecord(this int? pValue) {
            return (pValue == -1 || pValue == null);
        }

        private static SqlDbType GetDBType(System.Type theType) {
            SqlParameter param;
            System.ComponentModel.TypeConverter tc;
            param = new SqlParameter();
            tc = System.ComponentModel.TypeDescriptor.GetConverter(param.DbType);
            if (tc.CanConvertFrom(theType)) {
                param.DbType = (DbType)tc.ConvertFrom(theType.Name);
            } else {
                // try to forcefully convert
                try {
                    param.DbType = (DbType)tc.ConvertFrom(theType.Name);
                } catch (Exception) {
                    // ignore the exception
                }
            }
            return param.SqlDbType;
        }

        public static List<SqlMetaData> ConstructSqlMetaData<T>(T pModel) where T : new() {
            List<SqlMetaData> _MetaList = new List<SqlMetaData>();

            var xt = (T)Activator.CreateInstance(typeof(T));
            int fc = xt.GetType().GetMembers().Count();
            List<object> pv = new List<object>();
            List<SqlDataRecord> sqlRecs = new List<SqlDataRecord>();
            SqlMetaData sqlMD; ColumnDesc colMap;

            string fldNm; SqlDbType fldType; int fldLen, fldPrec, fldScale; bool fldIsIdentity, fldPersistData;
            foreach (var _en in pModel.GetType().GetProperties()) {
                colMap = ((ColumnDesc)_en.GetCustomAttributes(typeof(ColumnDesc), false)[0]);
                // Use attribute value by default
                fldNm = colMap.ColumnName;
                fldType = colMap.SqlType;
                fldLen = colMap.Length;
                fldPrec = colMap.Precision;
                fldScale = colMap.Scale;
                fldIsIdentity = colMap.IsIdentity;
                fldPersistData = colMap.DisplayOnly;
                if (fldPersistData) {
                    // set default value if no attribue is define
                    fldNm = fldNm == "" ? _en.Name : fldNm;
                    fldLen = fldLen == 0 ? 255 : fldLen;
                    fldType = fldType != SqlDbType.Variant ? fldType : GetTypeName(_en);
                    if (fldIsIdentity) {
                        sqlMD = new SqlMetaData(fldNm, SqlDbType.Int, true, false, SortOrder.Unspecified, -1);
                    } else if (fldType == SqlDbType.Char || fldType == SqlDbType.VarChar || fldType == SqlDbType.NChar || fldType == SqlDbType.NVarChar) {
                        sqlMD = new SqlMetaData(fldNm, fldType, fldLen);
                    } else if (fldType == SqlDbType.Decimal) {
                        sqlMD = new SqlMetaData(fldNm, fldType, System.Convert.ToByte(fldPrec), System.Convert.ToByte(fldScale));
                    } else {
                        sqlMD = new SqlMetaData(fldNm, fldType);
                    }
                    _MetaList.Add(sqlMD);
                }
            }
            return _MetaList;
        }

        public static Guid ToGuid(this Int32 value) {
            if (value >= 0) // if value is positive
                return new Guid(string.Format("00000000-0000-0000-0000-00{0:0000000000}", value));
            else if (value > Int32.MinValue) // if value is negative
                return new Guid(string.Format("00000000-0000-0000-0000-01{0:0000000000}", Math.Abs(value)));
            else //if (value == Int32.MinValue)
                return new Guid("00000000-0000-0000-0000-012147483648");  // Because Abs(-12147483648) generates a stack overflow due to being > 12147483647 (Int32.Max)
        }
    }
}

/* Obsoleted code

i = rec.Value.IndexOf('|');
if (i == -1)
{
    p1 = rec.Value;
    p2 = DayEnd(rec.Value);
}
else
{
    p1 = rec.Value.Substring(0, i);
    p2 = rec.Value.Substring(i + 1);
}

SetStringByName<T>(obj, pi.Name + "to", p2);

public static bool IsNullable<T>(T t) { return false; }

public static bool IsNullable<T>(T? t) where T : struct { return true; }
*/
