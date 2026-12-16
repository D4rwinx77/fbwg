package Box2D.Collision
{
   import Box2D.Collision.Shapes.b2CircleShape;
   import Box2D.Collision.Shapes.b2PolygonShape;
   import Box2D.Common.Math.b2Mat22;
   import Box2D.Common.Math.b2Math;
   import Box2D.Common.Math.b2Vec2;
   import Box2D.Common.Math.b2XForm;
   import Box2D.Common.b2Settings;
   
   public class b2Collision
   {
      
      public static const b2_nullFeature:uint = 255;
      
      private static var b2CollidePolyTempVec:b2Vec2 = new b2Vec2();
      
      public function b2Collision()
      {
         super();
      }
      
      public static function ClipSegmentToLine(param1:Array, param2:Array, param3:b2Vec2, param4:Number) : int
      {
         var _loc6_:* = 0;
         var _loc7_:b2Vec2 = null;
         var _loc9_:Number = NaN;
         var _loc11_:b2Vec2 = null;
         var _loc5_:ClipVertex = null;
         _loc6_ = 0;
         _loc7_ = null;
         var _loc8_:b2Vec2 = null;
         _loc9_ = NaN;
         var _loc10_:Number = NaN;
         _loc11_ = null;
         var _loc12_:ClipVertex = null;
         _loc6_ = 0;
         _loc5_ = param2[0];
         _loc7_ = _loc5_.v;
         _loc5_ = param2[1];
         _loc8_ = _loc5_.v;
         _loc9_ = b2Math.b2Dot(param3,_loc7_) - param4;
         var _loc13_:Number = b2Math.b2Dot(param3,_loc8_) - param4;
         if(_loc9_ <= 0)
         {
            var _loc14_:Number;
            param1[_loc14_ = _loc6_++] = param2[0];
         }
         if(_loc13_ <= 0)
         {
            param1[_loc14_ = _loc6_++] = param2[1];
         }
         if(_loc9_ * _loc13_ < 0)
         {
            _loc10_ = _loc9_ / (_loc9_ - _loc13_);
            _loc5_ = param1[_loc6_];
            _loc11_ = _loc5_.v;
            _loc11_.x = _loc7_.x + _loc10_ * (_loc8_.x - _loc7_.x);
            _loc11_.y = _loc7_.y + _loc10_ * (_loc8_.y - _loc7_.y);
            _loc5_ = param1[_loc6_];
            if(_loc9_ > 0)
            {
               _loc12_ = param2[0];
               _loc5_.id = _loc12_.id;
            }
            else
            {
               _loc12_ = param2[1];
               _loc5_.id = _loc12_.id;
            }
            _loc6_++;
         }
         return _loc6_;
      }
      
      public static function EdgeSeparation(param1:b2PolygonShape, param2:b2XForm, param3:int, param4:b2PolygonShape, param5:b2XForm) : Number
      {
         var _loc6_:b2Mat22 = null;
         var _loc7_:b2Vec2 = null;
         var _loc8_:Number = NaN;
         var _loc9_:int = param1.m_vertexCount;
         var _loc10_:Array = param1.m_vertices;
         var _loc11_:Array = param1.m_normals;
         var _loc12_:int = param4.m_vertexCount;
         var _loc13_:Array = param4.m_vertices;
         _loc6_ = param2.R;
         _loc7_ = _loc11_[param3];
         var _loc14_:Number = _loc6_.col1.x * _loc7_.x + _loc6_.col2.x * _loc7_.y;
         var _loc15_:Number = _loc6_.col1.y * _loc7_.x + _loc6_.col2.y * _loc7_.y;
         _loc6_ = param5.R;
         var _loc16_:Number = _loc6_.col1.x * _loc14_ + _loc6_.col1.y * _loc15_;
         var _loc17_:Number = _loc6_.col2.x * _loc14_ + _loc6_.col2.y * _loc15_;
         var _loc18_:int = 0;
         var _loc19_:Number = Number.MAX_VALUE;
         var _loc20_:int = 0;
         while(_loc20_ < _loc12_)
         {
            _loc7_ = _loc13_[_loc20_];
            _loc8_ = _loc7_.x * _loc16_ + _loc7_.y * _loc17_;
            if(_loc8_ < _loc19_)
            {
               _loc19_ = _loc8_;
               _loc18_ = _loc20_;
            }
            _loc20_++;
         }
         _loc7_ = _loc10_[param3];
         _loc6_ = param2.R;
         var _loc21_:Number = param2.position.x + (_loc6_.col1.x * _loc7_.x + _loc6_.col2.x * _loc7_.y);
         var _loc22_:Number = param2.position.y + (_loc6_.col1.y * _loc7_.x + _loc6_.col2.y * _loc7_.y);
         _loc7_ = _loc13_[_loc18_];
         _loc6_ = param5.R;
         var _loc23_:Number = param5.position.x + (_loc6_.col1.x * _loc7_.x + _loc6_.col2.x * _loc7_.y);
         var _loc24_:Number = param5.position.y + (_loc6_.col1.y * _loc7_.x + _loc6_.col2.y * _loc7_.y);
         _loc23_ -= _loc21_;
         _loc24_ -= _loc22_;
         return _loc23_ * _loc14_ + _loc24_ * _loc15_;
      }
      
      public static function FindMaxSeparation(param1:Array, param2:b2PolygonShape, param3:b2XForm, param4:b2PolygonShape, param5:b2XForm) : Number
      {
         var _loc6_:b2Vec2 = null;
         var _loc7_:b2Mat22 = null;
         var _loc8_:int = 0;
         var _loc9_:Number = NaN;
         var _loc10_:int = 0;
         var _loc11_:Number = NaN;
         var _loc12_:int = param2.m_vertexCount;
         var _loc13_:Array = param2.m_normals;
         _loc7_ = param5.R;
         _loc6_ = param4.m_centroid;
         var _loc14_:Number = param5.position.x + (_loc7_.col1.x * _loc6_.x + _loc7_.col2.x * _loc6_.y);
         var _loc15_:Number = param5.position.y + (_loc7_.col1.y * _loc6_.x + _loc7_.col2.y * _loc6_.y);
         _loc7_ = param3.R;
         _loc6_ = param2.m_centroid;
         _loc14_ -= param3.position.x + (_loc7_.col1.x * _loc6_.x + _loc7_.col2.x * _loc6_.y);
         _loc15_ -= param3.position.y + (_loc7_.col1.y * _loc6_.x + _loc7_.col2.y * _loc6_.y);
         var _loc16_:Number = _loc14_ * param3.R.col1.x + _loc15_ * param3.R.col1.y;
         var _loc17_:Number = _loc14_ * param3.R.col2.x + _loc15_ * param3.R.col2.y;
         var _loc18_:int = 0;
         var _loc19_:Number = -Number.MAX_VALUE;
         var _loc20_:int = 0;
         while(_loc20_ < _loc12_)
         {
            _loc6_ = _loc13_[_loc20_];
            _loc11_ = _loc6_.x * _loc16_ + _loc6_.y * _loc17_;
            if(_loc11_ > _loc19_)
            {
               _loc19_ = _loc11_;
               _loc18_ = _loc20_;
            }
            _loc20_++;
         }
         var _loc21_:Number = EdgeSeparation(param2,param3,_loc18_,param4,param5);
         if(_loc21_ > 0)
         {
            return _loc21_;
         }
         var _loc22_:int = _loc18_ - 1 >= 0 ? int(_loc18_ - 1) : int(_loc12_ - 1);
         var _loc23_:Number = EdgeSeparation(param2,param3,_loc22_,param4,param5);
         if(_loc23_ > 0)
         {
            return _loc23_;
         }
         var _loc24_:int = _loc18_ + 1 < _loc12_ ? int(_loc18_ + 1) : 0;
         var _loc25_:Number = EdgeSeparation(param2,param3,_loc24_,param4,param5);
         if(_loc25_ > 0)
         {
            return _loc25_;
         }
         if(_loc23_ > _loc21_ && _loc23_ > _loc25_)
         {
            _loc10_ = -1;
            _loc8_ = _loc22_;
            _loc9_ = _loc23_;
         }
         else
         {
            if(_loc25_ <= _loc21_)
            {
               param1[0] = _loc18_;
               return _loc21_;
            }
            _loc10_ = 1;
            _loc8_ = _loc24_;
            _loc9_ = _loc25_;
         }
         while(true)
         {
            if(_loc10_ == -1)
            {
               _loc18_ = _loc8_ - 1 >= 0 ? int(_loc8_ - 1) : int(_loc12_ - 1);
            }
            else
            {
               _loc18_ = _loc8_ + 1 < _loc12_ ? int(_loc8_ + 1) : 0;
            }
            _loc21_ = EdgeSeparation(param2,param3,_loc18_,param4,param5);
            if(_loc21_ > 0)
            {
               break;
            }
            if(_loc21_ <= _loc9_)
            {
               param1[0] = _loc8_;
               return _loc9_;
            }
            _loc8_ = _loc18_;
            _loc9_ = _loc21_;
         }
         return _loc21_;
      }
      
      public static function FindIncidentEdge(param1:Array, param2:b2PolygonShape, param3:b2XForm, param4:int, param5:b2PolygonShape, param6:b2XForm) : void
      {
         var _loc7_:b2Mat22 = null;
         var _loc8_:b2Vec2 = null;
         var _loc9_:ClipVertex = null;
         var _loc10_:Number = NaN;
         var _loc11_:int = param2.m_vertexCount;
         var _loc12_:Array = param2.m_normals;
         var _loc13_:int = param5.m_vertexCount;
         var _loc14_:Array = param5.m_vertices;
         var _loc15_:Array = param5.m_normals;
         _loc7_ = param3.R;
         _loc8_ = _loc12_[param4];
         var _loc16_:Number = _loc7_.col1.x * _loc8_.x + _loc7_.col2.x * _loc8_.y;
         var _loc17_:Number = _loc7_.col1.y * _loc8_.x + _loc7_.col2.y * _loc8_.y;
         _loc7_ = param6.R;
         var _loc18_:Number = _loc7_.col1.x * _loc16_ + _loc7_.col1.y * _loc17_;
         _loc17_ = _loc7_.col2.x * _loc16_ + _loc7_.col2.y * _loc17_;
         _loc16_ = _loc18_;
         var _loc19_:int = 0;
         var _loc20_:Number = Number.MAX_VALUE;
         var _loc21_:int = 0;
         while(_loc21_ < _loc13_)
         {
            _loc8_ = _loc15_[_loc21_];
            _loc10_ = _loc16_ * _loc8_.x + _loc17_ * _loc8_.y;
            if(_loc10_ < _loc20_)
            {
               _loc20_ = _loc10_;
               _loc19_ = _loc21_;
            }
            _loc21_++;
         }
         var _loc22_:int = _loc19_;
         var _loc23_:int = _loc22_ + 1 < _loc13_ ? int(_loc22_ + 1) : 0;
         _loc9_ = param1[0];
         _loc8_ = _loc14_[_loc22_];
         _loc7_ = param6.R;
         _loc9_.v.x = param6.position.x + (_loc7_.col1.x * _loc8_.x + _loc7_.col2.x * _loc8_.y);
         _loc9_.v.y = param6.position.y + (_loc7_.col1.y * _loc8_.x + _loc7_.col2.y * _loc8_.y);
         _loc9_.id.features.referenceEdge = param4;
         _loc9_.id.features.incidentEdge = _loc22_;
         _loc9_.id.features.incidentVertex = 0;
         _loc9_ = param1[1];
         _loc8_ = _loc14_[_loc23_];
         _loc7_ = param6.R;
         _loc9_.v.x = param6.position.x + (_loc7_.col1.x * _loc8_.x + _loc7_.col2.x * _loc8_.y);
         _loc9_.v.y = param6.position.y + (_loc7_.col1.y * _loc8_.x + _loc7_.col2.y * _loc8_.y);
         _loc9_.id.features.referenceEdge = param4;
         _loc9_.id.features.incidentEdge = _loc23_;
         _loc9_.id.features.incidentVertex = 1;
      }
      
      public static function b2CollidePolygons(param1:b2Manifold, param2:b2PolygonShape, param3:b2XForm, param4:b2PolygonShape, param5:b2XForm) : void
      {
         var _loc6_:ClipVertex = null;
         var _loc7_:b2PolygonShape = null;
         var _loc8_:b2PolygonShape = null;
         var _loc9_:int = 0;
         var _loc10_:uint = 0;
         var _loc11_:int = 0;
         var _loc12_:b2Vec2 = null;
         var _loc13_:Number = NaN;
         var _loc14_:b2ManifoldPoint = null;
         param1.pointCount = 0;
         var _loc15_:int = 0;
         var _loc16_:Array = [_loc15_];
         var _loc17_:Number = FindMaxSeparation(_loc16_,param2,param3,param4,param5);
         _loc15_ = int(_loc16_[0]);
         if(_loc17_ > 0)
         {
            return;
         }
         var _loc18_:int = 0;
         var _loc19_:Array = [_loc18_];
         var _loc20_:Number = FindMaxSeparation(_loc19_,param4,param5,param2,param3);
         _loc18_ = int(_loc19_[0]);
         if(_loc20_ > 0)
         {
            return;
         }
         var _loc21_:b2XForm = new b2XForm();
         var _loc22_:b2XForm = new b2XForm();
         var _loc23_:Number = 0.98;
         var _loc24_:Number = 0.001;
         if(_loc20_ > _loc23_ * _loc17_ + _loc24_)
         {
            _loc7_ = param4;
            _loc8_ = param2;
            _loc21_.Set(param5);
            _loc22_.Set(param3);
            _loc9_ = _loc18_;
            _loc10_ = 1;
         }
         else
         {
            _loc7_ = param2;
            _loc8_ = param4;
            _loc21_.Set(param3);
            _loc22_.Set(param5);
            _loc9_ = _loc15_;
            _loc10_ = 0;
         }
         var _loc25_:Array = [new ClipVertex(),new ClipVertex()];
         FindIncidentEdge(_loc25_,_loc7_,_loc21_,_loc9_,_loc8_,_loc22_);
         var _loc26_:int = _loc7_.m_vertexCount;
         var _loc27_:Array = _loc7_.m_vertices;
         var _loc28_:b2Vec2 = _loc27_[_loc9_];
         var _loc29_:b2Vec2 = _loc28_.Copy();
         if(_loc9_ + 1 < _loc26_)
         {
            _loc28_ = _loc27_[int(_loc9_ + 1)];
            _loc12_ = _loc28_.Copy();
         }
         else
         {
            _loc28_ = _loc27_[0];
            _loc12_ = _loc28_.Copy();
         }
         var _loc30_:b2Vec2 = b2Math.SubtractVV(_loc12_,_loc29_);
         var _loc31_:b2Vec2 = b2Math.b2MulMV(_loc21_.R,b2Math.SubtractVV(_loc12_,_loc29_));
         _loc31_.Normalize();
         var _loc32_:b2Vec2 = b2Math.b2CrossVF(_loc31_,1);
         _loc29_ = b2Math.b2MulX(_loc21_,_loc29_);
         _loc12_ = b2Math.b2MulX(_loc21_,_loc12_);
         var _loc33_:Number = b2Math.b2Dot(_loc32_,_loc29_);
         var _loc34_:Number = -b2Math.b2Dot(_loc31_,_loc29_);
         var _loc35_:Number = b2Math.b2Dot(_loc31_,_loc12_);
         var _loc36_:Array = [new ClipVertex(),new ClipVertex()];
         var _loc37_:Array = [new ClipVertex(),new ClipVertex()];
         _loc11_ = ClipSegmentToLine(_loc36_,_loc25_,_loc31_.Negative(),_loc34_);
         if(_loc11_ < 2)
         {
            return;
         }
         _loc11_ = ClipSegmentToLine(_loc37_,_loc36_,_loc31_,_loc35_);
         if(_loc11_ < 2)
         {
            return;
         }
         param1.normal = _loc10_ ? _loc32_.Negative() : _loc32_.Copy();
         var _loc38_:int = 0;
         var _loc39_:int = 0;
         while(_loc39_ < b2Settings.b2_maxManifoldPoints)
         {
            _loc6_ = _loc37_[_loc39_];
            _loc13_ = b2Math.b2Dot(_loc32_,_loc6_.v) - _loc33_;
            if(_loc13_ <= 0)
            {
               _loc14_ = param1.points[_loc38_];
               _loc14_.separation = _loc13_;
               _loc14_.localPoint1 = b2Math.b2MulXT(param3,_loc6_.v);
               _loc14_.localPoint2 = b2Math.b2MulXT(param5,_loc6_.v);
               _loc14_.id.key = _loc6_.id._key;
               _loc14_.id.features.flip = _loc10_;
               _loc38_++;
            }
            _loc39_++;
         }
         param1.pointCount = _loc38_;
      }
      
      public static function b2CollideCircles(param1:b2Manifold, param2:b2CircleShape, param3:b2XForm, param4:b2CircleShape, param5:b2XForm) : void
      {
         var _loc6_:b2Mat22 = null;
         var _loc7_:b2Vec2 = null;
         var _loc8_:Number = NaN;
         var _loc9_:Number = NaN;
         var _loc10_:Number = NaN;
         param1.pointCount = 0;
         _loc6_ = param3.R;
         _loc7_ = param2.m_localPosition;
         var _loc11_:Number = param3.position.x + (_loc6_.col1.x * _loc7_.x + _loc6_.col2.x * _loc7_.y);
         var _loc12_:Number = param3.position.y + (_loc6_.col1.y * _loc7_.x + _loc6_.col2.y * _loc7_.y);
         _loc6_ = param5.R;
         _loc7_ = param4.m_localPosition;
         var _loc13_:Number = param5.position.x + (_loc6_.col1.x * _loc7_.x + _loc6_.col2.x * _loc7_.y);
         var _loc14_:Number = param5.position.y + (_loc6_.col1.y * _loc7_.x + _loc6_.col2.y * _loc7_.y);
         var _loc15_:Number = _loc13_ - _loc11_;
         var _loc16_:Number = _loc14_ - _loc12_;
         var _loc17_:Number = _loc15_ * _loc15_ + _loc16_ * _loc16_;
         var _loc18_:Number = param2.m_radius;
         var _loc19_:Number = param4.m_radius;
         var _loc20_:Number = _loc18_ + _loc19_;
         if(_loc17_ > _loc20_ * _loc20_)
         {
            return;
         }
         if(_loc17_ < Number.MIN_VALUE)
         {
            _loc8_ = -_loc20_;
            param1.normal.Set(0,1);
         }
         else
         {
            _loc9_ = Math.sqrt(_loc17_);
            _loc8_ = _loc9_ - _loc20_;
            _loc10_ = 1 / _loc9_;
            param1.normal.x = _loc10_ * _loc15_;
            param1.normal.y = _loc10_ * _loc16_;
         }
         param1.pointCount = 1;
         var _loc21_:b2ManifoldPoint = param1.points[0];
         _loc21_.id.key = 0;
         _loc21_.separation = _loc8_;
         _loc11_ += _loc18_ * param1.normal.x;
         _loc12_ += _loc18_ * param1.normal.y;
         _loc13_ -= _loc19_ * param1.normal.x;
         _loc14_ -= _loc19_ * param1.normal.y;
         var _loc22_:Number = 0.5 * (_loc11_ + _loc13_);
         var _loc23_:Number = 0.5 * (_loc12_ + _loc14_);
         var _loc24_:Number = _loc22_ - param3.position.x;
         var _loc25_:Number = _loc23_ - param3.position.y;
         _loc21_.localPoint1.x = _loc24_ * param3.R.col1.x + _loc25_ * param3.R.col1.y;
         _loc21_.localPoint1.y = _loc24_ * param3.R.col2.x + _loc25_ * param3.R.col2.y;
         _loc24_ = _loc22_ - param5.position.x;
         _loc25_ = _loc23_ - param5.position.y;
         _loc21_.localPoint2.x = _loc24_ * param5.R.col1.x + _loc25_ * param5.R.col1.y;
         _loc21_.localPoint2.y = _loc24_ * param5.R.col2.x + _loc25_ * param5.R.col2.y;
      }
      
      public static function b2CollidePolygonAndCircle(param1:b2Manifold, param2:b2PolygonShape, param3:b2XForm, param4:b2CircleShape, param5:b2XForm) : void
      {
         var _loc6_:b2ManifoldPoint = null;
         var _loc7_:Number = NaN;
         var _loc8_:Number = NaN;
         var _loc9_:Number = NaN;
         var _loc10_:Number = NaN;
         var _loc11_:b2Vec2 = null;
         var _loc12_:b2Mat22 = null;
         var _loc13_:Number = NaN;
         var _loc14_:Number = NaN;
         var _loc15_:Number = NaN;
         var _loc16_:Number = NaN;
         param1.pointCount = 0;
         _loc12_ = param5.R;
         _loc11_ = param4.m_localPosition;
         var _loc17_:Number = param5.position.x + (_loc12_.col1.x * _loc11_.x + _loc12_.col2.x * _loc11_.y);
         var _loc18_:Number = param5.position.y + (_loc12_.col1.y * _loc11_.x + _loc12_.col2.y * _loc11_.y);
         _loc7_ = _loc17_ - param3.position.x;
         _loc8_ = _loc18_ - param3.position.y;
         _loc12_ = param3.R;
         var _loc19_:Number = _loc7_ * _loc12_.col1.x + _loc8_ * _loc12_.col1.y;
         var _loc20_:Number = _loc7_ * _loc12_.col2.x + _loc8_ * _loc12_.col2.y;
         var _loc21_:int = 0;
         var _loc22_:Number = -Number.MAX_VALUE;
         var _loc23_:Number = param4.m_radius;
         var _loc24_:int = param2.m_vertexCount;
         var _loc25_:Array = param2.m_vertices;
         var _loc26_:Array = param2.m_normals;
         var _loc27_:int = 0;
         while(_loc27_ < _loc24_)
         {
            _loc11_ = _loc25_[_loc27_];
            _loc7_ = _loc19_ - _loc11_.x;
            _loc8_ = _loc20_ - _loc11_.y;
            _loc11_ = _loc26_[_loc27_];
            _loc16_ = _loc11_.x * _loc7_ + _loc11_.y * _loc8_;
            if(_loc16_ > _loc23_)
            {
               return;
            }
            if(_loc16_ > _loc22_)
            {
               _loc22_ = _loc16_;
               _loc21_ = _loc27_;
            }
            _loc27_++;
         }
         if(_loc22_ < Number.MIN_VALUE)
         {
            param1.pointCount = 1;
            _loc11_ = _loc26_[_loc21_];
            _loc12_ = param3.R;
            param1.normal.x = _loc12_.col1.x * _loc11_.x + _loc12_.col2.x * _loc11_.y;
            param1.normal.y = _loc12_.col1.y * _loc11_.x + _loc12_.col2.y * _loc11_.y;
            _loc6_ = param1.points[0];
            _loc6_.id.features.incidentEdge = _loc21_;
            _loc6_.id.features.incidentVertex = b2_nullFeature;
            _loc6_.id.features.referenceEdge = 0;
            _loc6_.id.features.flip = 0;
            _loc9_ = _loc17_ - _loc23_ * param1.normal.x;
            _loc10_ = _loc18_ - _loc23_ * param1.normal.y;
            _loc7_ = _loc9_ - param3.position.x;
            _loc8_ = _loc10_ - param3.position.y;
            _loc12_ = param3.R;
            _loc6_.localPoint1.x = _loc7_ * _loc12_.col1.x + _loc8_ * _loc12_.col1.y;
            _loc6_.localPoint1.y = _loc7_ * _loc12_.col2.x + _loc8_ * _loc12_.col2.y;
            _loc7_ = _loc9_ - param5.position.x;
            _loc8_ = _loc10_ - param5.position.y;
            _loc12_ = param5.R;
            _loc6_.localPoint2.x = _loc7_ * _loc12_.col1.x + _loc8_ * _loc12_.col1.y;
            _loc6_.localPoint2.y = _loc7_ * _loc12_.col2.x + _loc8_ * _loc12_.col2.y;
            _loc6_.separation = _loc22_ - _loc23_;
            return;
         }
         var _loc28_:int = _loc21_;
         var _loc29_:int = _loc28_ + 1 < _loc24_ ? int(_loc28_ + 1) : 0;
         _loc11_ = _loc25_[_loc28_];
         var _loc30_:b2Vec2 = _loc25_[_loc29_];
         var _loc31_:Number = _loc30_.x - _loc11_.x;
         var _loc32_:Number = _loc30_.y - _loc11_.y;
         var _loc33_:Number = Math.sqrt(_loc31_ * _loc31_ + _loc32_ * _loc32_);
         _loc31_ /= _loc33_;
         _loc32_ /= _loc33_;
         _loc7_ = _loc19_ - _loc11_.x;
         _loc8_ = _loc20_ - _loc11_.y;
         var _loc34_:Number = _loc7_ * _loc31_ + _loc8_ * _loc32_;
         _loc6_ = param1.points[0];
         if(_loc34_ <= 0)
         {
            _loc14_ = _loc11_.x;
            _loc15_ = _loc11_.y;
            _loc6_.id.features.incidentEdge = b2_nullFeature;
            _loc6_.id.features.incidentVertex = _loc28_;
         }
         else if(_loc34_ >= _loc33_)
         {
            _loc14_ = _loc30_.x;
            _loc15_ = _loc30_.y;
            _loc6_.id.features.incidentEdge = b2_nullFeature;
            _loc6_.id.features.incidentVertex = _loc29_;
         }
         else
         {
            _loc14_ = _loc31_ * _loc34_ + _loc11_.x;
            _loc15_ = _loc32_ * _loc34_ + _loc11_.y;
            _loc6_.id.features.incidentEdge = _loc21_;
            _loc6_.id.features.incidentVertex = b2_nullFeature;
         }
         _loc7_ = _loc19_ - _loc14_;
         _loc8_ = _loc20_ - _loc15_;
         _loc13_ = Math.sqrt(_loc7_ * _loc7_ + _loc8_ * _loc8_);
         _loc7_ /= _loc13_;
         _loc8_ /= _loc13_;
         if(_loc13_ > _loc23_)
         {
            return;
         }
         param1.pointCount = 1;
         _loc12_ = param3.R;
         param1.normal.x = _loc12_.col1.x * _loc7_ + _loc12_.col2.x * _loc8_;
         param1.normal.y = _loc12_.col1.y * _loc7_ + _loc12_.col2.y * _loc8_;
         _loc9_ = _loc17_ - _loc23_ * param1.normal.x;
         _loc10_ = _loc18_ - _loc23_ * param1.normal.y;
         _loc7_ = _loc9_ - param3.position.x;
         _loc8_ = _loc10_ - param3.position.y;
         _loc12_ = param3.R;
         _loc6_.localPoint1.x = _loc7_ * _loc12_.col1.x + _loc8_ * _loc12_.col1.y;
         _loc6_.localPoint1.y = _loc7_ * _loc12_.col2.x + _loc8_ * _loc12_.col2.y;
         _loc7_ = _loc9_ - param5.position.x;
         _loc8_ = _loc10_ - param5.position.y;
         _loc12_ = param5.R;
         _loc6_.localPoint2.x = _loc7_ * _loc12_.col1.x + _loc8_ * _loc12_.col1.y;
         _loc6_.localPoint2.y = _loc7_ * _loc12_.col2.x + _loc8_ * _loc12_.col2.y;
         _loc6_.separation = _loc13_ - _loc23_;
         _loc6_.id.features.referenceEdge = 0;
         _loc6_.id.features.flip = 0;
      }
      
      public static function b2TestOverlap(param1:b2AABB, param2:b2AABB) : Boolean
      {
         var _loc3_:b2Vec2 = param2.lowerBound;
         var _loc4_:b2Vec2 = param1.upperBound;
         var _loc5_:Number = _loc3_.x - _loc4_.x;
         var _loc6_:Number = _loc3_.y - _loc4_.y;
         _loc3_ = param1.lowerBound;
         _loc4_ = param2.upperBound;
         var _loc7_:Number = _loc3_.x - _loc4_.x;
         var _loc8_:Number = _loc3_.y - _loc4_.y;
         if(_loc5_ > 0 || _loc6_ > 0)
         {
            return false;
         }
         if(_loc7_ > 0 || _loc8_ > 0)
         {
            return false;
         }
         return true;
      }
   }
}

