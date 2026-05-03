package oracle.apps.xdo.template.rtf.util.barcoder;
import java.util.Hashtable;
import java.lang.reflect.Method;
import oracle.apps.xdo.template.rtf.util.XDOBarcodeEncoder;
import oracle.apps.xdo.common.log.Logger;
// This class name will be used in the register vendor
// field in the template.

public class BarcodeUtil implements XDOBarcodeEncoder
// The class implements the XDOBarcodeEncoder interface
{

// This is the barcode vendor id that is used in the
// register vendor field and format-barcode fields
public static final String BARCODE_VENDOR_ID = "idautomation";

// The hashtable is used to store references to
// the encoding methods
public static final Hashtable<String,Method> ENCODERS = new Hashtable<String,Method>(10);
// public static final Hashtable <Object,Object> ENCODERS=new Hashtable<Object,Object>();

// The BarcodeUtil class needs to be instantiated
public static final BarcodeUtil mUtility = new BarcodeUtil();

// This is the main code that is executed in the class,
// it is loading the methods for the encoding into the hashtable.
// In this case we are loading the three code128 encoding
// methods we have created.
static {
  try {
    Class[] clazz = new Class[] { "".getClass() };

    ENCODERS.put("interleaved2of5",mUtility.getClass().getMethod("interleaved2of5",clazz));
    ENCODERS.put("code39",mUtility.getClass().getMethod("code39",clazz));
    ENCODERS.put("Code39Mod43",mUtility.getClass().getMethod("Code39Mod43",clazz));
    
  } catch (Exception e) {
    // This is using the XML Publisher logging class to push
    // errors to the XMLP log file.
    Logger.log(e,5);
  }
}

// The getVendorID method is called from the template layer
// at runtime to ensure the correct encoding method are used
public final String getVendorID()
{
  return BARCODE_VENDOR_ID;
}

//The isSupported method is called to ensure that the
// encoding method called from the template is actually
// present in this class.
// If not then XMLP will report this in the log.
public final boolean isSupported(String s)
{
  if(s != null)
    return ENCODERS.containsKey(s.trim().toLowerCase());
  else
    return false;
}
// The encode method is called to then call the appropriate
// encoding method, in this example the code128a/b/c methods.
public final String encode(String s, String s1)
{
  if(s != null && s1 != null)
  {
    try {
      Method method = (Method)ENCODERS.get(s1.trim().toLowerCase());
      if(method != null)
        return (String)method.invoke(this, new Object[] {s});
      else
        return s;
    } catch(Exception exception) {
       Logger.log(exception,5);
    }
    
    return s;
  } else {
    return s;
  }
}

/** This is the complete method for interleaved2of5
 */

  public static final String interleaved2of5( String DataToEncode )
    {
        String Printable_string = "";
        String OnlyCorrectData = "";
        String DataToPrint = "";
        int CurrentChar;
        int i=1;
        int CurrentValue=0;
        int weightedTotal=0;

        DataToEncode = DataToEncode.trim();

            for(i = 1; i <= DataToEncode.length(); i++ )
            {
                //Add only numbers to OnlyCorrectData string
                CurrentChar = (int)DataToEncode.charAt(i-1);
                if((CurrentChar < 58) && (CurrentChar > 47))
                {
                    OnlyCorrectData = OnlyCorrectData + (char)DataToEncode.charAt(i-1);
                }
            }
            DataToEncode = OnlyCorrectData;

            //Check for an even number of digits, add 0 if not even
            if( (DataToEncode.length() % 2) == 1 )
            {
                DataToEncode = '0' + DataToEncode;
            }

            for( i = 1; i <= DataToEncode.length(); i += 2 )
            {
                //Get the value of each number pair (ex: 5 and 6 = 5*10+6 =56)
                CurrentChar = ((((int)DataToEncode.charAt(i-1))-48)*10) + (((int)DataToEncode.charAt(i))-48);
                //Get the ASCII value of CurrentChar according to chart by adding to the value
                // (old process) DataToPrint = DataToPrint + (char)(CurrentChar + 130);
               if( CurrentChar < 94 )
                  DataToPrint = DataToPrint + (char)(CurrentChar + 33);
               if( CurrentChar > 93 )
                  DataToPrint = DataToPrint + (char)(CurrentChar + 103);
            }

            //Get PrintableString
            Printable_string = (char)(203) + DataToPrint + (char)(204) + ' ';

            //Return PrintableString
            return Printable_string;
    }

/** This is the complete method for Code39
 */

  public static final String code39( String DataToEncode )
    {
            String DataToPrint = "";
            String OnlyCorrectData = "";
            String Printable_string = "";
            int CurrentChar=0;
            int CurrentValue=0;
            DataToEncode = DataToEncode.trim();

            //only pass correct data
            for( int i = 1; i <= DataToEncode.length(); i++ )
            {
                //Get each character value one at a time
                CurrentChar = (int)(DataToEncode.charAt(i-1));
                //Get the value of CurrentChar according to MOD43
                //0-9
                if( (CurrentChar < 58) && (CurrentChar > 47) )
                {
                    OnlyCorrectData = OnlyCorrectData + DataToEncode.charAt(i-1);
                }
                //A-Z
                if( (CurrentChar < 91) && (CurrentChar > 64) )
                {
                    OnlyCorrectData = OnlyCorrectData + DataToEncode.charAt(i-1);
                }
                //Space
                if( CurrentChar == ( 32 ) )
                {
                    OnlyCorrectData = OnlyCorrectData + DataToEncode.charAt(i-1);
                }
                //-
                if( CurrentChar == ( 45 ) )
                {
                    OnlyCorrectData = OnlyCorrectData + DataToEncode.charAt(i-1);
                }
                //.
                if( CurrentChar == ( 46 ) )
                {
                    OnlyCorrectData = OnlyCorrectData + DataToEncode.charAt(i-1);
                }
                //$
                if( CurrentChar == ( 36 ) )
                {
                    OnlyCorrectData = OnlyCorrectData + DataToEncode.charAt(i-1);
                }
                ///
                if( CurrentChar == ( 47 ) )
                {
                    OnlyCorrectData = OnlyCorrectData + DataToEncode.charAt(i-1);
                }
                //+
                if( CurrentChar == ( 43 ) )
                {
                    OnlyCorrectData = OnlyCorrectData + DataToEncode.charAt(i-1);
                }
                //%
                if( CurrentChar == ( 37 ) )
                {
                    OnlyCorrectData = OnlyCorrectData + DataToEncode.charAt(i-1);
                }
            }
            DataToEncode = OnlyCorrectData;

            //Get Printable String
            Printable_string = "!" + DataToEncode  + "!" + " ";

            //Return PrintableString
            return Printable_string;

    }

/** This is the complete method for Code39Mod43
 */


    public String Code39Mod43( String DataToEncode )
    {
            String DataToPrint = "";
            int CheckDigit='0';
            String OnlyCorrectData = "";
            String Printable_string = "";
            int CurrentChar=0;
            int CurrentValue=0;
            int weightedTotal=0;
            int CheckDigitValue=0;
            DataToEncode = DataToEncode.trim();

            //only pass correct data
            for( int i = 1; i <= DataToEncode.length(); i++ )
            {
                //Get each character value one at a time
                CurrentChar = (int)(DataToEncode.charAt(i-1));
                //Get the value of CurrentChar according to MOD43
                //0-9
                if( (CurrentChar < 58) && (CurrentChar > 47) )
                {
                    OnlyCorrectData = OnlyCorrectData + DataToEncode.charAt(i-1);
                }
                //A-Z
                if( (CurrentChar < 91) && (CurrentChar > 64) )
                {
                    OnlyCorrectData = OnlyCorrectData + DataToEncode.charAt(i-1);
                }
                //Space
                if( CurrentChar == ( 32 ) )
                {
                    OnlyCorrectData = OnlyCorrectData + DataToEncode.charAt(i-1);
                }
                //-
                if( CurrentChar == ( 45 ) )
                {
                    OnlyCorrectData = OnlyCorrectData + DataToEncode.charAt(i-1);
                }
                //.
                if( CurrentChar == ( 46 ) )
                {
                    OnlyCorrectData = OnlyCorrectData + DataToEncode.charAt(i-1);
                }
                //$
                if( CurrentChar == ( 36 ) )
                {
                    OnlyCorrectData = OnlyCorrectData + DataToEncode.charAt(i-1);
                }
                ///
                if( CurrentChar == ( 47 ) )
                {
                    OnlyCorrectData = OnlyCorrectData + DataToEncode.charAt(i-1);
                }
                //+
                if( CurrentChar == ( 43 ) )
                {
                    OnlyCorrectData = OnlyCorrectData + DataToEncode.charAt(i-1);
                }
                //%
                if( CurrentChar == ( 37 ) )
                {
                    OnlyCorrectData = OnlyCorrectData + DataToEncode.charAt(i-1);
                }
            }
            DataToEncode = OnlyCorrectData;
            weightedTotal = 0;

            for( int i = 1; i <= DataToEncode.length(); i++ )
            {
                //Get each character value one at a time
                CurrentChar = (int)(DataToEncode.charAt(i-1));
                //Get the value of CurrentChar according to MOD43
                //0-9
                if( (CurrentChar < 58) && (CurrentChar > 47) )
                {
                    CurrentValue = (int)CurrentChar - 48;
                }
                //A-Z
                if( ((int)CurrentChar < 91) && ((int)CurrentChar > 64) )
                {
                    CurrentValue = (int)CurrentChar - 55;
                }
                //Space
                if( CurrentChar == ( 32 ) )
                {
                    CurrentValue = 38;
                }
                //-
                if( CurrentChar == ( 45 ) )
                {
                    CurrentValue = 36;
                }
                //.
                if( CurrentChar == ( 46 ) )
                {
                    CurrentValue = 37;
                }
                //$
                if( CurrentChar == ( 36 ) )
                {
                    CurrentValue = 39;
                }
                ///
                if( CurrentChar == ( 47 ) )
                {
                    CurrentValue = 40;
                }
                //+
                if( CurrentChar == ( 43 ) )
                {
                    CurrentValue = 41;
                }
                //%
                if( CurrentChar == ( 37 ) )
                {
                    CurrentValue = 42;
                }
                //To print the barcode symbol representing a space you will
                //to type or print "=" (the equal character) instead of a space character.
                if( CurrentChar == ( 32 ) )
                {
                    CurrentChar = ( 61 );
                }
                //gather data to print
                DataToPrint = DataToPrint + (char)CurrentChar;
                //add the values together
                weightedTotal = weightedTotal + CurrentValue;
            }
            //divide the WeightedTotal by 43 and get the remainder, this is the CheckDigit
            CheckDigitValue = weightedTotal % 43;
            //Assign values to characters
            //0-9
            if( CheckDigitValue < 10 )
            {
                CheckDigit = CheckDigitValue + 48;
            }
            //A-Z
            if( (CheckDigitValue < 36) && (CheckDigitValue > 9) )
            {
                CheckDigit = CheckDigitValue + 55;
            }
            //Space
            if( CheckDigitValue == 38 )
            {
                CheckDigit = 61;
            }
            //-
            if( CheckDigitValue == 36 )
            {
                CheckDigit = 45;
            }
            //.
            if( CheckDigitValue == 37 )
            {
                CheckDigit = 46;
            }
            //$
            if( CheckDigitValue == 39 )
            {
                CheckDigit = 36;
            }
            ///
            if( CheckDigitValue == 40 )
            {
                CheckDigit = 47;
            }
            //+
            if( CheckDigitValue == 41 )
            {
                CheckDigit = 43;
            }
            //%
            if( CheckDigitValue == 42 )
            {
                CheckDigit = 37;
            }

            //Get Printable String
            Printable_string = "!" + DataToPrint + (char)CheckDigit + "!" + " ";

            //Return PrintableString
            return Printable_string;

    }

    
}
