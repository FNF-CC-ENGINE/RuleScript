package rulescript.std;

import Type as HxType;
import Type.ValueType;

class SafeType
{
	public static var checkBlocked:Null<(name:String) -> Bool> = null;
	public static var blacklist:Null<Array<String>> = null;

	public static function matches(name:String, list:Null<Array<String>>):Bool
	{
		if (name == null || name.length == 0 || list == null)
			return false;

		for (rule in list)
		{
			if (rule == null || rule.length == 0)
				continue;

			if (StringTools.endsWith(rule, "."))
			{
				if (StringTools.startsWith(name, rule))
					return true;
			}
			else if (name == rule || StringTools.startsWith(name, rule + "."))
			{
				return true;
			}
		}

		return false;
	}

	public static function isBlockedName(name:String):Bool
	{
		if (name == null || name.length == 0)
			return true;

		if (checkBlocked != null)
			return checkBlocked(name);

		return matches(name, blacklist);
	}

	public static function isBlockedClass(cl:Class<Dynamic>):Bool
	{
		if (cl == null)
			return true;
		final name = try HxType.getClassName(cl) catch (_:Dynamic) null;
		return isBlockedName(name);
	}

	public static function isBlockedEnum(e:Enum<Dynamic>):Bool
	{
		if (e == null)
			return true;
		final name = try HxType.getEnumName(e) catch (_:Dynamic) null;
		return isBlockedName(name);
	}

	public static function guardClass(cl:Class<Dynamic>):Class<Dynamic>
	{
		if (isBlockedClass(cl))
			throw new haxe.Exception('Access to class is restricted');
		return cl;
	}

	public static function guardEnum(e:Enum<Dynamic>):Enum<Dynamic>
	{
		if (isBlockedEnum(e))
			throw new haxe.Exception('Access to enum is restricted');
		return e;
	}

	public static function getClass<T>(o:T):Null<Class<T>>
	{
		final cl = HxType.getClass(o);
		return (cl == null || isBlockedClass(cl)) ? null : cl;
	}

	public static function getEnum(o:EnumValue):Null<Enum<Dynamic>>
	{
		final e = HxType.getEnum(o);
		return (e == null || isBlockedEnum(e)) ? null : e;
	}

	public static function getSuperClass(c:Class<Dynamic>):Null<Class<Dynamic>>
	{
		guardClass(c);
		final sup = HxType.getSuperClass(c);
		return (sup == null || isBlockedClass(sup)) ? null : sup;
	}

	public static function getClassName(c:Class<Dynamic>):String
	{
		guardClass(c);
		return HxType.getClassName(c);
	}

	public static function getEnumName(e:Enum<Dynamic>):String
	{
		guardEnum(e);
		return HxType.getEnumName(e);
	}

	public static function resolveClass(name:String):Null<Class<Dynamic>>
	{
		if (isBlockedName(name))
			return null;
		final cl = HxType.resolveClass(name);
		return (cl == null || isBlockedClass(cl)) ? null : cl;
	}

	public static function resolveEnum(name:String):Null<Enum<Dynamic>>
	{
		if (isBlockedName(name))
			return null;
		final e = HxType.resolveEnum(name);
		return (e == null || isBlockedEnum(e)) ? null : e;
	}

	public static function createInstance<T>(cl:Class<T>, args:Array<Dynamic>):T
	{
		guardClass(cl);
		return HxType.createInstance(cl, args ?? []);
	}

	public static function createEmptyInstance<T>(cl:Class<T>):T
	{
		guardClass(cl);
		return HxType.createEmptyInstance(cl);
	}

	public static function createEnum<T>(e:Enum<T>, constr:String, ?params:Array<Dynamic>):T
	{
		guardEnum(e);
		return HxType.createEnum(e, constr, params);
	}

	public static function createEnumIndex<T>(e:Enum<T>, index:Int, ?params:Array<Dynamic>):T
	{
		guardEnum(e);
		return HxType.createEnumIndex(e, index, params);
	}

	public static function getInstanceFields(c:Class<Dynamic>):Array<String>
	{
		guardClass(c);
		return HxType.getInstanceFields(c);
	}

	public static function getClassFields(c:Class<Dynamic>):Array<String>
	{
		guardClass(c);
		return HxType.getClassFields(c);
	}

	public static function getEnumConstructs(e:Enum<Dynamic>):Array<String>
	{
		guardEnum(e);
		return HxType.getEnumConstructs(e);
	}

	public static function typeof(v:Dynamic):ValueType
	{
		final t = HxType.typeof(v);
		return switch (t)
		{
			case TClass(c) if (isBlockedClass(c)): TUnknown;
			case TEnum(e) if (isBlockedEnum(e)): TUnknown;
			default: t;
		};
	}

	public static function enumEq<T:EnumValue>(a:T, b:T):Bool
	{
		return HxType.enumEq(a, b);
	}

	public static function enumConstructor(e:EnumValue):String
	{
		return HxType.enumConstructor(e);
	}

	public static function enumParameters(e:EnumValue):Array<Dynamic>
	{
		return HxType.enumParameters(e);
	}

	public static function enumIndex(e:EnumValue):Int
	{
		return HxType.enumIndex(e);
	}

	public static function allEnums<T>(e:Enum<T>):Array<T>
	{
		guardEnum(e);
		return HxType.allEnums(e);
	}
}