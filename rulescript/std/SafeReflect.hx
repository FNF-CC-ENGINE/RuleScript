package rulescript.std;

import Reflect as HxReflect;

class SafeReflect
{
	static function guardTarget(o:Dynamic):Void
	{
		if (o == null)
			return;

		if (Std.isOfType(o, Class))
		{
			SafeType.guardClass(cast o);
			return;
		}

		if (Std.isOfType(o, Enum))
		{
			SafeType.guardEnum(cast o);
			return;
		}

		final cl = HxReflect.isObject(o) ? Type.getClass(o) : null;
		if (cl != null)
			SafeType.guardClass(cl);
	}

	public static function hasField(o:Dynamic, field:String):Bool
	{
		guardTarget(o);
		return HxReflect.hasField(o, field);
	}

	public static function field(o:Dynamic, field:String):Dynamic
	{
		guardTarget(o);
		return HxReflect.field(o, field);
	}

	public static function setField(o:Dynamic, field:String, value:Dynamic):Void
	{
		guardTarget(o);
		HxReflect.setField(o, field, value);
	}

	public static function getProperty(o:Dynamic, field:String):Dynamic
	{
		guardTarget(o);
		return HxReflect.getProperty(o, field);
	}

	public static function setProperty(o:Dynamic, field:String, value:Dynamic):Void
	{
		guardTarget(o);
		HxReflect.setProperty(o, field, value);
	}

	public static function callMethod(o:Dynamic, func:haxe.Constraints.Function, args:Array<Dynamic>):Dynamic
	{
		guardTarget(o);
		#if rulescript_use_hl_fixes
		return Tools.__hl_callMethod(func, args);
		#else
		return HxReflect.callMethod(o, func, args);
		#end
	}

	public static function fields(o:Dynamic):Array<String>
	{
		guardTarget(o);
		return HxReflect.fields(o);
	}

	public static function isFunction(f:Dynamic):Bool
	{
		return HxReflect.isFunction(f);
	}

	public static function compare<T>(a:T, b:T):Int
	{
		return HxReflect.compare(a, b);
	}

	public static function compareMethods(f1:Dynamic, f2:Dynamic):Bool
	{
		return HxReflect.compareMethods(f1, f2);
	}

	public static function isObject(v:Dynamic):Bool
	{
		if (v == null)
			return false;
		if (Std.isOfType(v, Class) && SafeType.isBlockedClass(cast v))
			return false;
		if (Std.isOfType(v, Enum) && SafeType.isBlockedEnum(cast v))
			return false;
		final cl = Type.getClass(v);
		if (cl != null && SafeType.isBlockedClass(cl))
			return false;
		return HxReflect.isObject(v);
	}

	public static function isEnumValue(v:Dynamic):Bool
	{
		return HxReflect.isEnumValue(v);
	}

	public static function deleteField(o:Dynamic, field:String):Bool
	{
		guardTarget(o);
		return HxReflect.deleteField(o, field);
	}

	public static function copy<T>(o:Null<T>):Null<T>
	{
		guardTarget(o);
		return HxReflect.copy(o);
	}

	public static function makeVarArgs<T>(f:Array<Dynamic>->T):Dynamic
	{
		return HxReflect.makeVarArgs(f);
	}
}