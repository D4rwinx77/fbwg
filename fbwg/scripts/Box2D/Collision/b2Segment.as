package Box2D.Collision
{
   import Box2D.Common.Math.b2Vec2;
   
   public class b2Segment
   {
      
      public var p1:b2Vec2 = new b2Vec2();
      
      public var p2:b2Vec2 = new b2Vec2();
      
      public function b2Segment()
      {
         super();
      }
      
      public function TestSegment(param1:Array, param2:b2Vec2, param3:b2Segment, param4:Number) : Boolean
      {
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc8_:Number = NaN;
         var _loc9_:Number = NaN;
         var _loc10_:b2Vec2 = param3.p1;
         var _loc11_:Number = param3.p2.x - _loc10_.x;
         var _loc12_:Number = param3.p2.y - _loc10_.y;
         var _loc13_:Number = this.p2.x - this.p1.x;
         var _loc14_:Number;
         var _loc15_:Number = _loc14_ = this.p2.y - this.p1.y;
         var _loc16_:Number = -_loc13_;
         var _loc17_:Number = 100 * Number.MIN_VALUE;
         var _loc18_:Number = -(_loc11_ * _loc15_ + _loc12_ * _loc16_);
         if(_loc18_ > _loc17_)
         {
            _loc5_ = _loc10_.x - this.p1.x;
            _loc6_ = _loc10_.y - this.p1.y;
            _loc7_ = _loc5_ * _loc15_ + _loc6_ * _loc16_;
            if(0 <= _loc7_ && _loc7_ <= param4 * _loc18_)
            {
               _loc8_ = -_loc11_ * _loc6_ + _loc12_ * _loc5_;
               if(-_loc17_ * _loc18_ <= _loc8_ && _loc8_ <= _loc18_ * (1 + _loc17_))
               {
                  _loc7_ /= _loc18_;
                  _loc9_ = Math.sqrt(_loc15_ * _loc15_ + _loc16_ * _loc16_);
                  _loc15_ /= _loc9_;
                  _loc16_ /= _loc9_;
                  param1[0] = _loc7_;
                  param2.Set(_loc15_,_loc16_);
                  return true;
               }
            }
         }
         return false;
      }
   }
}

