package Box2D.Dynamics.Contacts
{
   import Box2D.Collision.b2Manifold;
   import Box2D.Collision.b2ManifoldPoint;
   import Box2D.Common.Math.b2Mat22;
   import Box2D.Common.Math.b2Math;
   import Box2D.Common.Math.b2Vec2;
   import Box2D.Common.b2Settings;
   import Box2D.Dynamics.b2Body;
   import Box2D.Dynamics.b2TimeStep;
   
   public class b2ContactSolver
   {
      
      public var m_step:b2TimeStep;
      
      public var m_allocator:*;
      
      public var m_constraints:Array;
      
      public var m_constraintCount:int;
      
      public function b2ContactSolver(param1:b2TimeStep, param2:Array, param3:int, param4:*)
      {
         var _loc5_:b2Contact = null;
         var _loc6_:int = 0;
         var _loc7_:b2Vec2 = null;
         var _loc8_:b2Mat22 = null;
         var _loc9_:b2Body = null;
         var _loc10_:b2Body = null;
         var _loc11_:int = 0;
         var _loc12_:Array = null;
         var _loc13_:Number = NaN;
         var _loc14_:Number = NaN;
         var _loc15_:Number = NaN;
         var _loc16_:Number = NaN;
         var _loc17_:Number = NaN;
         var _loc18_:Number = NaN;
         var _loc19_:Number = NaN;
         var _loc20_:Number = NaN;
         var _loc21_:int = 0;
         var _loc22_:b2Manifold = null;
         var _loc23_:Number = NaN;
         var _loc24_:Number = NaN;
         var _loc25_:b2ContactConstraint = null;
         var _loc26_:uint = 0;
         var _loc27_:b2ManifoldPoint = null;
         var _loc28_:b2ContactConstraintPoint = null;
         var _loc29_:Number = NaN;
         var _loc30_:Number = NaN;
         var _loc31_:Number = NaN;
         var _loc32_:Number = NaN;
         var _loc33_:Number = NaN;
         var _loc34_:Number = NaN;
         var _loc35_:Number = NaN;
         var _loc36_:Number = NaN;
         var _loc37_:Number = NaN;
         var _loc38_:Number = NaN;
         var _loc39_:Number = NaN;
         var _loc40_:Number = NaN;
         var _loc41_:Number = NaN;
         var _loc42_:Number = NaN;
         var _loc43_:Number = NaN;
         var _loc44_:Number = NaN;
         var _loc45_:Number = NaN;
         var _loc46_:Number = NaN;
         this.m_step = new b2TimeStep();
         this.m_constraints = new Array();
         super();
         this.m_step.dt = param1.dt;
         this.m_step.inv_dt = param1.inv_dt;
         this.m_step.maxIterations = param1.maxIterations;
         this.m_allocator = param4;
         this.m_constraintCount = 0;
         _loc6_ = 0;
         while(_loc6_ < param3)
         {
            _loc5_ = param2[_loc6_];
            this.m_constraintCount += _loc5_.m_manifoldCount;
            _loc6_++;
         }
         _loc6_ = 0;
         while(_loc6_ < this.m_constraintCount)
         {
            this.m_constraints[_loc6_] = new b2ContactConstraint();
            _loc6_++;
         }
         var _loc47_:int = 0;
         _loc6_ = 0;
         while(_loc6_ < param3)
         {
            _loc5_ = param2[_loc6_];
            _loc9_ = _loc5_.m_shape1.m_body;
            _loc10_ = _loc5_.m_shape2.m_body;
            _loc11_ = _loc5_.m_manifoldCount;
            _loc12_ = _loc5_.GetManifolds();
            _loc13_ = _loc5_.m_friction;
            _loc14_ = _loc5_.m_restitution;
            _loc15_ = _loc9_.m_linearVelocity.x;
            _loc16_ = _loc9_.m_linearVelocity.y;
            _loc17_ = _loc10_.m_linearVelocity.x;
            _loc18_ = _loc10_.m_linearVelocity.y;
            _loc19_ = _loc9_.m_angularVelocity;
            _loc20_ = _loc10_.m_angularVelocity;
            _loc21_ = 0;
            while(_loc21_ < _loc11_)
            {
               _loc22_ = _loc12_[_loc21_];
               _loc23_ = _loc22_.normal.x;
               _loc24_ = _loc22_.normal.y;
               _loc25_ = this.m_constraints[_loc47_];
               _loc25_.body1 = _loc9_;
               _loc25_.body2 = _loc10_;
               _loc25_.manifold = _loc22_;
               _loc25_.normal.x = _loc23_;
               _loc25_.normal.y = _loc24_;
               _loc25_.pointCount = _loc22_.pointCount;
               _loc25_.friction = _loc13_;
               _loc25_.restitution = _loc14_;
               _loc26_ = 0;
               while(_loc26_ < _loc25_.pointCount)
               {
                  _loc27_ = _loc22_.points[_loc26_];
                  _loc28_ = _loc25_.points[_loc26_];
                  _loc28_.normalImpulse = _loc27_.normalImpulse;
                  _loc28_.tangentImpulse = _loc27_.tangentImpulse;
                  _loc28_.separation = _loc27_.separation;
                  _loc28_.positionImpulse = 0;
                  _loc28_.localAnchor1.SetV(_loc27_.localPoint1);
                  _loc28_.localAnchor2.SetV(_loc27_.localPoint2);
                  _loc8_ = _loc9_.m_xf.R;
                  _loc31_ = _loc27_.localPoint1.x - _loc9_.m_sweep.localCenter.x;
                  _loc32_ = _loc27_.localPoint1.y - _loc9_.m_sweep.localCenter.y;
                  _loc29_ = _loc8_.col1.x * _loc31_ + _loc8_.col2.x * _loc32_;
                  _loc32_ = _loc8_.col1.y * _loc31_ + _loc8_.col2.y * _loc32_;
                  _loc31_ = _loc29_;
                  _loc28_.r1.Set(_loc31_,_loc32_);
                  _loc8_ = _loc10_.m_xf.R;
                  _loc33_ = _loc27_.localPoint2.x - _loc10_.m_sweep.localCenter.x;
                  _loc34_ = _loc27_.localPoint2.y - _loc10_.m_sweep.localCenter.y;
                  _loc29_ = _loc8_.col1.x * _loc33_ + _loc8_.col2.x * _loc34_;
                  _loc34_ = _loc8_.col1.y * _loc33_ + _loc8_.col2.y * _loc34_;
                  _loc33_ = _loc29_;
                  _loc28_.r2.Set(_loc33_,_loc34_);
                  _loc35_ = _loc31_ * _loc31_ + _loc32_ * _loc32_;
                  _loc36_ = _loc33_ * _loc33_ + _loc34_ * _loc34_;
                  _loc37_ = _loc31_ * _loc23_ + _loc32_ * _loc24_;
                  _loc38_ = _loc33_ * _loc23_ + _loc34_ * _loc24_;
                  _loc39_ = _loc9_.m_invMass + _loc10_.m_invMass;
                  _loc39_ = _loc39_ + (_loc9_.m_invI * (_loc35_ - _loc37_ * _loc37_) + _loc10_.m_invI * (_loc36_ - _loc38_ * _loc38_));
                  _loc28_.normalMass = 1 / _loc39_;
                  _loc40_ = _loc9_.m_mass * _loc9_.m_invMass + _loc10_.m_mass * _loc10_.m_invMass;
                  _loc40_ = _loc40_ + (_loc9_.m_mass * _loc9_.m_invI * (_loc35_ - _loc37_ * _loc37_) + _loc10_.m_mass * _loc10_.m_invI * (_loc36_ - _loc38_ * _loc38_));
                  _loc28_.equalizedMass = 1 / _loc40_;
                  _loc41_ = _loc24_;
                  _loc42_ = -_loc23_;
                  _loc43_ = _loc31_ * _loc41_ + _loc32_ * _loc42_;
                  _loc44_ = _loc33_ * _loc41_ + _loc34_ * _loc42_;
                  _loc45_ = _loc9_.m_invMass + _loc10_.m_invMass;
                  _loc45_ = _loc45_ + (_loc9_.m_invI * (_loc35_ - _loc43_ * _loc43_) + _loc10_.m_invI * (_loc36_ - _loc44_ * _loc44_));
                  _loc28_.tangentMass = 1 / _loc45_;
                  _loc28_.velocityBias = 0;
                  if(_loc28_.separation > 0)
                  {
                     _loc28_.velocityBias = -60 * _loc28_.separation;
                  }
                  _loc29_ = _loc17_ + -_loc20_ * _loc34_ - _loc15_ - -_loc19_ * _loc32_;
                  _loc30_ = _loc18_ + _loc20_ * _loc33_ - _loc16_ - _loc19_ * _loc31_;
                  _loc46_ = _loc25_.normal.x * _loc29_ + _loc25_.normal.y * _loc30_;
                  if(_loc46_ < -b2Settings.b2_velocityThreshold)
                  {
                     _loc28_.velocityBias += -_loc25_.restitution * _loc46_;
                  }
                  _loc26_++;
               }
               _loc47_++;
               _loc21_++;
            }
            _loc6_++;
         }
      }
      
      public function InitVelocityConstraints(param1:b2TimeStep) : void
      {
         var _loc7_:b2Body = null;
         var _loc2_:b2Vec2 = null;
         var _loc3_:b2Vec2 = null;
         var _loc4_:b2Mat22 = null;
         var _loc5_:b2ContactConstraint = null;
         var _loc6_:b2Body = null;
         _loc7_ = null;
         var _loc8_:Number = NaN;
         var _loc9_:Number = NaN;
         var _loc10_:Number = NaN;
         var _loc11_:Number = NaN;
         var _loc12_:Number = NaN;
         var _loc13_:Number = NaN;
         var _loc14_:Number = NaN;
         var _loc15_:Number = NaN;
         var _loc16_:Number = NaN;
         var _loc17_:int = 0;
         var _loc18_:int = 0;
         var _loc19_:b2ContactConstraintPoint = null;
         var _loc20_:Number = NaN;
         var _loc21_:Number = NaN;
         var _loc22_:b2ContactConstraintPoint = null;
         var _loc23_:int = 0;
         while(_loc23_ < this.m_constraintCount)
         {
            _loc5_ = this.m_constraints[_loc23_];
            _loc6_ = _loc5_.body1;
            _loc7_ = _loc5_.body2;
            _loc8_ = _loc6_.m_invMass;
            _loc9_ = _loc6_.m_invI;
            _loc10_ = _loc7_.m_invMass;
            _loc11_ = _loc7_.m_invI;
            _loc12_ = _loc5_.normal.x;
            _loc14_ = _loc13_ = _loc5_.normal.y;
            _loc15_ = -_loc12_;
            if(param1.warmStarting)
            {
               _loc18_ = _loc5_.pointCount;
               _loc17_ = 0;
               while(_loc17_ < _loc18_)
               {
                  _loc19_ = _loc5_.points[_loc17_];
                  _loc19_.normalImpulse *= param1.dtRatio;
                  _loc19_.tangentImpulse *= param1.dtRatio;
                  _loc20_ = _loc19_.normalImpulse * _loc12_ + _loc19_.tangentImpulse * _loc14_;
                  _loc21_ = _loc19_.normalImpulse * _loc13_ + _loc19_.tangentImpulse * _loc15_;
                  _loc6_.m_angularVelocity -= _loc9_ * (_loc19_.r1.x * _loc21_ - _loc19_.r1.y * _loc20_);
                  _loc6_.m_linearVelocity.x -= _loc8_ * _loc20_;
                  _loc6_.m_linearVelocity.y -= _loc8_ * _loc21_;
                  _loc7_.m_angularVelocity += _loc11_ * (_loc19_.r2.x * _loc21_ - _loc19_.r2.y * _loc20_);
                  _loc7_.m_linearVelocity.x += _loc10_ * _loc20_;
                  _loc7_.m_linearVelocity.y += _loc10_ * _loc21_;
                  _loc17_++;
               }
            }
            else
            {
               _loc18_ = _loc5_.pointCount;
               _loc17_ = 0;
               while(_loc17_ < _loc18_)
               {
                  _loc22_ = _loc5_.points[_loc17_];
                  _loc22_.normalImpulse = 0;
                  _loc22_.tangentImpulse = 0;
                  _loc17_++;
               }
            }
            _loc23_++;
         }
      }
      
      public function SolveVelocityConstraints() : void
      {
         var _loc1_:int = 0;
         var _loc2_:b2ContactConstraintPoint = null;
         var _loc3_:Number = NaN;
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc8_:Number = NaN;
         var _loc9_:Number = NaN;
         var _loc10_:Number = NaN;
         var _loc11_:Number = NaN;
         var _loc12_:Number = NaN;
         var _loc13_:Number = NaN;
         var _loc14_:Number = NaN;
         var _loc15_:Number = NaN;
         var _loc16_:Number = NaN;
         var _loc17_:b2Mat22 = null;
         var _loc18_:b2Vec2 = null;
         var _loc19_:b2ContactConstraint = null;
         var _loc20_:b2Body = null;
         var _loc21_:b2Body = null;
         var _loc22_:Number = NaN;
         var _loc23_:Number = NaN;
         var _loc24_:b2Vec2 = null;
         var _loc25_:b2Vec2 = null;
         var _loc26_:Number = NaN;
         var _loc27_:Number = NaN;
         var _loc28_:Number = NaN;
         var _loc29_:Number = NaN;
         var _loc30_:Number = NaN;
         var _loc31_:Number = NaN;
         var _loc32_:Number = NaN;
         var _loc33_:Number = NaN;
         var _loc34_:Number = NaN;
         var _loc35_:Number = NaN;
         var _loc36_:int = 0;
         var _loc37_:Number = NaN;
         var _loc38_:int = 0;
         while(_loc38_ < this.m_constraintCount)
         {
            _loc19_ = this.m_constraints[_loc38_];
            _loc20_ = _loc19_.body1;
            _loc21_ = _loc19_.body2;
            _loc22_ = _loc20_.m_angularVelocity;
            _loc23_ = _loc21_.m_angularVelocity;
            _loc24_ = _loc20_.m_linearVelocity;
            _loc25_ = _loc21_.m_linearVelocity;
            _loc26_ = _loc20_.m_invMass;
            _loc27_ = _loc20_.m_invI;
            _loc28_ = _loc21_.m_invMass;
            _loc29_ = _loc21_.m_invI;
            _loc30_ = _loc19_.normal.x;
            _loc32_ = _loc31_ = _loc19_.normal.y;
            _loc33_ = -_loc30_;
            _loc34_ = _loc19_.friction;
            _loc36_ = _loc19_.pointCount;
            _loc1_ = 0;
            while(_loc1_ < _loc36_)
            {
               _loc2_ = _loc19_.points[_loc1_];
               _loc7_ = _loc25_.x + -_loc23_ * _loc2_.r2.y - _loc24_.x - -_loc22_ * _loc2_.r1.y;
               _loc8_ = _loc25_.y + _loc23_ * _loc2_.r2.x - _loc24_.y - _loc22_ * _loc2_.r1.x;
               _loc9_ = _loc7_ * _loc30_ + _loc8_ * _loc31_;
               _loc11_ = -_loc2_.normalMass * (_loc9_ - _loc2_.velocityBias);
               _loc10_ = _loc7_ * _loc32_ + _loc8_ * _loc33_;
               _loc12_ = _loc2_.tangentMass * -_loc10_;
               _loc13_ = b2Math.b2Max(_loc2_.normalImpulse + _loc11_,0);
               _loc11_ = _loc13_ - _loc2_.normalImpulse;
               _loc37_ = _loc34_ * _loc2_.normalImpulse;
               _loc14_ = b2Math.b2Clamp(_loc2_.tangentImpulse + _loc12_,-_loc37_,_loc37_);
               _loc12_ = _loc14_ - _loc2_.tangentImpulse;
               _loc15_ = _loc11_ * _loc30_ + _loc12_ * _loc32_;
               _loc16_ = _loc11_ * _loc31_ + _loc12_ * _loc33_;
               _loc24_.x -= _loc26_ * _loc15_;
               _loc24_.y -= _loc26_ * _loc16_;
               _loc22_ -= _loc27_ * (_loc2_.r1.x * _loc16_ - _loc2_.r1.y * _loc15_);
               _loc25_.x += _loc28_ * _loc15_;
               _loc25_.y += _loc28_ * _loc16_;
               _loc23_ += _loc29_ * (_loc2_.r2.x * _loc16_ - _loc2_.r2.y * _loc15_);
               _loc2_.normalImpulse = _loc13_;
               _loc2_.tangentImpulse = _loc14_;
               _loc1_++;
            }
            _loc20_.m_angularVelocity = _loc22_;
            _loc21_.m_angularVelocity = _loc23_;
            _loc38_++;
         }
      }
      
      public function FinalizeVelocityConstraints() : void
      {
         var _loc1_:b2ContactConstraint = null;
         var _loc2_:b2Manifold = null;
         var _loc3_:int = 0;
         var _loc4_:b2ManifoldPoint = null;
         var _loc5_:b2ContactConstraintPoint = null;
         var _loc6_:int = 0;
         while(_loc6_ < this.m_constraintCount)
         {
            _loc1_ = this.m_constraints[_loc6_];
            _loc2_ = _loc1_.manifold;
            _loc3_ = 0;
            while(_loc3_ < _loc1_.pointCount)
            {
               _loc4_ = _loc2_.points[_loc3_];
               _loc5_ = _loc1_.points[_loc3_];
               _loc4_.normalImpulse = _loc5_.normalImpulse;
               _loc4_.tangentImpulse = _loc5_.tangentImpulse;
               _loc3_++;
            }
            _loc6_++;
         }
      }
      
      public function SolvePositionConstraints(param1:Number) : Boolean
      {
         var _loc2_:b2Mat22 = null;
         var _loc3_:b2Vec2 = null;
         var _loc4_:b2ContactConstraint = null;
         var _loc5_:b2Body = null;
         var _loc6_:b2Body = null;
         var _loc7_:b2Vec2 = null;
         var _loc8_:Number = NaN;
         var _loc9_:b2Vec2 = null;
         var _loc10_:Number = NaN;
         var _loc11_:Number = NaN;
         var _loc12_:Number = NaN;
         var _loc13_:Number = NaN;
         var _loc14_:Number = NaN;
         var _loc15_:Number = NaN;
         var _loc16_:Number = NaN;
         var _loc17_:int = 0;
         var _loc18_:int = 0;
         var _loc19_:b2ContactConstraintPoint = null;
         var _loc20_:Number = NaN;
         var _loc21_:Number = NaN;
         var _loc22_:Number = NaN;
         var _loc23_:Number = NaN;
         var _loc24_:Number = NaN;
         var _loc25_:Number = NaN;
         var _loc26_:Number = NaN;
         var _loc27_:Number = NaN;
         var _loc28_:Number = NaN;
         var _loc29_:Number = NaN;
         var _loc30_:Number = NaN;
         var _loc31_:Number = NaN;
         var _loc32_:Number = NaN;
         var _loc33_:Number = NaN;
         var _loc34_:Number = NaN;
         var _loc35_:Number = NaN;
         var _loc36_:Number = NaN;
         var _loc37_:Number = 0;
         var _loc38_:int = 0;
         while(_loc38_ < this.m_constraintCount)
         {
            _loc4_ = this.m_constraints[_loc38_];
            _loc5_ = _loc4_.body1;
            _loc6_ = _loc4_.body2;
            _loc7_ = _loc5_.m_sweep.c;
            _loc8_ = _loc5_.m_sweep.a;
            _loc9_ = _loc6_.m_sweep.c;
            _loc10_ = _loc6_.m_sweep.a;
            _loc11_ = _loc5_.m_mass * _loc5_.m_invMass;
            _loc12_ = _loc5_.m_mass * _loc5_.m_invI;
            _loc13_ = _loc6_.m_mass * _loc6_.m_invMass;
            _loc14_ = _loc6_.m_mass * _loc6_.m_invI;
            _loc15_ = _loc4_.normal.x;
            _loc16_ = _loc4_.normal.y;
            _loc17_ = _loc4_.pointCount;
            _loc18_ = 0;
            while(_loc18_ < _loc17_)
            {
               _loc19_ = _loc4_.points[_loc18_];
               _loc2_ = _loc5_.m_xf.R;
               _loc3_ = _loc5_.m_sweep.localCenter;
               _loc20_ = _loc19_.localAnchor1.x - _loc3_.x;
               _loc21_ = _loc19_.localAnchor1.y - _loc3_.y;
               _loc24_ = _loc2_.col1.x * _loc20_ + _loc2_.col2.x * _loc21_;
               _loc21_ = _loc2_.col1.y * _loc20_ + _loc2_.col2.y * _loc21_;
               _loc20_ = _loc24_;
               _loc2_ = _loc6_.m_xf.R;
               _loc3_ = _loc6_.m_sweep.localCenter;
               _loc22_ = _loc19_.localAnchor2.x - _loc3_.x;
               _loc23_ = _loc19_.localAnchor2.y - _loc3_.y;
               _loc24_ = _loc2_.col1.x * _loc22_ + _loc2_.col2.x * _loc23_;
               _loc23_ = _loc2_.col1.y * _loc22_ + _loc2_.col2.y * _loc23_;
               _loc22_ = _loc24_;
               _loc25_ = _loc7_.x + _loc20_;
               _loc26_ = _loc7_.y + _loc21_;
               _loc27_ = _loc9_.x + _loc22_;
               _loc28_ = _loc9_.y + _loc23_;
               _loc29_ = _loc27_ - _loc25_;
               _loc30_ = _loc28_ - _loc26_;
               _loc31_ = _loc29_ * _loc15_ + _loc30_ * _loc16_ + _loc19_.separation;
               _loc37_ = b2Math.b2Min(_loc37_,_loc31_);
               _loc32_ = param1 * b2Math.b2Clamp(_loc31_ + b2Settings.b2_linearSlop,-b2Settings.b2_maxLinearCorrection,0);
               _loc33_ = -_loc19_.equalizedMass * _loc32_;
               _loc34_ = _loc19_.positionImpulse;
               _loc19_.positionImpulse = b2Math.b2Max(_loc34_ + _loc33_,0);
               _loc33_ = _loc19_.positionImpulse - _loc34_;
               _loc35_ = _loc33_ * _loc15_;
               _loc36_ = _loc33_ * _loc16_;
               _loc7_.x -= _loc11_ * _loc35_;
               _loc7_.y -= _loc11_ * _loc36_;
               _loc8_ -= _loc12_ * (_loc20_ * _loc36_ - _loc21_ * _loc35_);
               _loc5_.m_sweep.a = _loc8_;
               _loc5_.SynchronizeTransform();
               _loc9_.x += _loc13_ * _loc35_;
               _loc9_.y += _loc13_ * _loc36_;
               _loc10_ += _loc14_ * (_loc22_ * _loc36_ - _loc23_ * _loc35_);
               _loc6_.m_sweep.a = _loc10_;
               _loc6_.SynchronizeTransform();
               _loc18_++;
            }
            _loc38_++;
         }
         return _loc37_ >= -1.5 * b2Settings.b2_linearSlop;
      }
   }
}

