package Box2D.Collision
{
   import Box2D.Collision.Shapes.b2Shape;
   import Box2D.Common.Math.b2Sweep;
   import Box2D.Common.Math.b2Vec2;
   import Box2D.Common.Math.b2XForm;
   import Box2D.Common.b2Settings;
   
   public class b2TimeOfImpact
   {
      
      public static var s_p1:b2Vec2 = new b2Vec2();
      
      public static var s_p2:b2Vec2 = new b2Vec2();
      
      public static var s_xf1:b2XForm = new b2XForm();
      
      public static var s_xf2:b2XForm = new b2XForm();
      
      public function b2TimeOfImpact()
      {
         super();
      }
      
      public static function TimeOfImpact(param1:b2Shape, param2:b2Sweep, param3:b2Shape, param4:b2Sweep) : Number
      {
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc8_:b2XForm = null;
         var _loc9_:b2XForm = null;
         var _loc10_:Number = NaN;
         var _loc11_:Number = NaN;
         var _loc12_:Number = NaN;
         var _loc13_:Number = NaN;
         var _loc14_:Number = param1.m_sweepRadius;
         var _loc15_:Number = param3.m_sweepRadius;
         var _loc16_:Number = param2.t0;
         var _loc17_:Number = param2.c.x - param2.c0.x;
         var _loc18_:Number = param2.c.y - param2.c0.y;
         var _loc19_:Number = param4.c.x - param4.c0.x;
         var _loc20_:Number = param4.c.y - param4.c0.y;
         var _loc21_:Number = param2.a - param2.a0;
         var _loc22_:Number = param4.a - param4.a0;
         var _loc23_:Number = 0;
         var _loc24_:b2Vec2 = s_p1;
         var _loc25_:b2Vec2 = s_p2;
         var _loc26_:int = 20;
         var _loc27_:int = 0;
         var _loc28_:Number = 0;
         var _loc29_:Number = 0;
         var _loc30_:Number = 0;
         var _loc31_:Number = 0;
         while(true)
         {
            _loc7_ = (1 - _loc23_) * _loc16_ + _loc23_;
            _loc8_ = s_xf1;
            _loc9_ = s_xf2;
            param2.GetXForm(_loc8_,_loc7_);
            param4.GetXForm(_loc9_,_loc7_);
            _loc30_ = b2Distance.Distance(_loc24_,_loc25_,param1,_loc8_,param3,_loc9_);
            if(_loc27_ == 0)
            {
               if(_loc30_ > 2 * b2Settings.b2_toiSlop)
               {
                  _loc31_ = 1.5 * b2Settings.b2_toiSlop;
               }
               else
               {
                  _loc5_ = 0.05 * b2Settings.b2_toiSlop;
                  _loc6_ = _loc30_ - 0.5 * b2Settings.b2_toiSlop;
                  _loc31_ = _loc5_ > _loc6_ ? Number(_loc5_) : Number(_loc6_);
               }
            }
            if(_loc30_ - _loc31_ < 0.05 * b2Settings.b2_toiSlop || _loc27_ == _loc26_)
            {
               break;
            }
            _loc28_ = _loc25_.x - _loc24_.x;
            _loc29_ = _loc25_.y - _loc24_.y;
            _loc10_ = Math.sqrt(_loc28_ * _loc28_ + _loc29_ * _loc29_);
            _loc28_ /= _loc10_;
            _loc29_ /= _loc10_;
            _loc11_ = _loc28_ * (_loc17_ - _loc19_) + _loc29_ * (_loc18_ - _loc20_) + (_loc21_ < 0 ? -_loc21_ : _loc21_) * _loc14_ + (_loc22_ < 0 ? -_loc22_ : _loc22_) * _loc15_;
            if(_loc11_ == 0)
            {
               _loc23_ = 1;
               break;
            }
            _loc12_ = (_loc30_ - _loc31_) / _loc11_;
            _loc13_ = _loc23_ + _loc12_;
            if(_loc13_ < 0 || 1 < _loc13_)
            {
               _loc23_ = 1;
               break;
            }
            if(_loc13_ < (1 + 100 * Number.MIN_VALUE) * _loc23_)
            {
               break;
            }
            _loc23_ = _loc13_;
            _loc27_++;
         }
         return _loc23_;
      }
   }
}

