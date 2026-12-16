package Box2D.Dynamics.Joints
{
   import Box2D.Common.Math.b2Mat22;
   import Box2D.Common.Math.b2Vec2;
   import Box2D.Common.b2Settings;
   import Box2D.Dynamics.b2Body;
   import Box2D.Dynamics.b2TimeStep;
   
   public class b2GearJoint extends b2Joint
   {
      
      public var m_ground1:b2Body;
      
      public var m_ground2:b2Body;
      
      public var m_revolute1:b2RevoluteJoint;
      
      public var m_prismatic1:b2PrismaticJoint;
      
      public var m_revolute2:b2RevoluteJoint;
      
      public var m_prismatic2:b2PrismaticJoint;
      
      public var m_groundAnchor1:b2Vec2;
      
      public var m_groundAnchor2:b2Vec2;
      
      public var m_localAnchor1:b2Vec2;
      
      public var m_localAnchor2:b2Vec2;
      
      public var m_J:b2Jacobian;
      
      public var m_constant:Number;
      
      public var m_ratio:Number;
      
      public var m_mass:Number;
      
      public var m_force:Number;
      
      public function b2GearJoint(param1:b2GearJointDef)
      {
         var _loc2_:Number = NaN;
         var _loc3_:Number = NaN;
         this.m_groundAnchor1 = new b2Vec2();
         this.m_groundAnchor2 = new b2Vec2();
         this.m_localAnchor1 = new b2Vec2();
         this.m_localAnchor2 = new b2Vec2();
         this.m_J = new b2Jacobian();
         super(param1);
         var _loc4_:int = param1.joint1.m_type;
         var _loc5_:int = param1.joint2.m_type;
         this.m_revolute1 = null;
         this.m_prismatic1 = null;
         this.m_revolute2 = null;
         this.m_prismatic2 = null;
         this.m_ground1 = param1.joint1.m_body1;
         m_body1 = param1.joint1.m_body2;
         if(_loc4_ == b2Joint.e_revoluteJoint)
         {
            this.m_revolute1 = param1.joint1 as b2RevoluteJoint;
            this.m_groundAnchor1.SetV(this.m_revolute1.m_localAnchor1);
            this.m_localAnchor1.SetV(this.m_revolute1.m_localAnchor2);
            _loc2_ = this.m_revolute1.GetJointAngle();
         }
         else
         {
            this.m_prismatic1 = param1.joint1 as b2PrismaticJoint;
            this.m_groundAnchor1.SetV(this.m_prismatic1.m_localAnchor1);
            this.m_localAnchor1.SetV(this.m_prismatic1.m_localAnchor2);
            _loc2_ = this.m_prismatic1.GetJointTranslation();
         }
         this.m_ground2 = param1.joint2.m_body1;
         m_body2 = param1.joint2.m_body2;
         if(_loc5_ == b2Joint.e_revoluteJoint)
         {
            this.m_revolute2 = param1.joint2 as b2RevoluteJoint;
            this.m_groundAnchor2.SetV(this.m_revolute2.m_localAnchor1);
            this.m_localAnchor2.SetV(this.m_revolute2.m_localAnchor2);
            _loc3_ = this.m_revolute2.GetJointAngle();
         }
         else
         {
            this.m_prismatic2 = param1.joint2 as b2PrismaticJoint;
            this.m_groundAnchor2.SetV(this.m_prismatic2.m_localAnchor1);
            this.m_localAnchor2.SetV(this.m_prismatic2.m_localAnchor2);
            _loc3_ = this.m_prismatic2.GetJointTranslation();
         }
         this.m_ratio = param1.ratio;
         this.m_constant = _loc2_ + this.m_ratio * _loc3_;
         this.m_force = 0;
      }
      
      override public function GetAnchor1() : b2Vec2
      {
         return m_body1.GetWorldPoint(this.m_localAnchor1);
      }
      
      override public function GetAnchor2() : b2Vec2
      {
         return m_body2.GetWorldPoint(this.m_localAnchor2);
      }
      
      override public function GetReactionForce() : b2Vec2
      {
         return new b2Vec2(this.m_force * this.m_J.linear2.x,this.m_force * this.m_J.linear2.y);
      }
      
      override public function GetReactionTorque() : Number
      {
         var _loc1_:b2Mat22 = m_body2.m_xf.R;
         var _loc2_:Number = this.m_localAnchor1.x - m_body2.m_sweep.localCenter.x;
         var _loc3_:Number = this.m_localAnchor1.y - m_body2.m_sweep.localCenter.y;
         var _loc4_:Number = _loc1_.col1.x * _loc2_ + _loc1_.col2.x * _loc3_;
         _loc3_ = _loc1_.col1.y * _loc2_ + _loc1_.col2.y * _loc3_;
         _loc2_ = _loc4_;
         return this.m_force * this.m_J.angular2 - (_loc2_ * (this.m_force * this.m_J.linear2.y) - _loc3_ * (this.m_force * this.m_J.linear2.x));
      }
      
      public function GetRatio() : Number
      {
         return this.m_ratio;
      }
      
      override public function InitVelocityConstraints(param1:b2TimeStep) : void
      {
         var _loc2_:Number = NaN;
         var _loc3_:Number = NaN;
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc6_:b2Mat22 = null;
         var _loc7_:b2Vec2 = null;
         var _loc8_:Number = NaN;
         var _loc9_:Number = NaN;
         var _loc10_:Number = NaN;
         var _loc11_:b2Body = this.m_ground1;
         var _loc12_:b2Body = this.m_ground2;
         var _loc13_:b2Body = m_body1;
         var _loc14_:b2Body = m_body2;
         var _loc15_:Number = 0;
         this.m_J.SetZero();
         if(this.m_revolute1)
         {
            this.m_J.angular1 = -1;
            _loc15_ += _loc13_.m_invI;
         }
         else
         {
            _loc6_ = _loc11_.m_xf.R;
            _loc7_ = this.m_prismatic1.m_localXAxis1;
            _loc2_ = _loc6_.col1.x * _loc7_.x + _loc6_.col2.x * _loc7_.y;
            _loc3_ = _loc6_.col1.y * _loc7_.x + _loc6_.col2.y * _loc7_.y;
            _loc6_ = _loc13_.m_xf.R;
            _loc4_ = this.m_localAnchor1.x - _loc13_.m_sweep.localCenter.x;
            _loc5_ = this.m_localAnchor1.y - _loc13_.m_sweep.localCenter.y;
            _loc9_ = _loc6_.col1.x * _loc4_ + _loc6_.col2.x * _loc5_;
            _loc5_ = _loc6_.col1.y * _loc4_ + _loc6_.col2.y * _loc5_;
            _loc4_ = _loc9_;
            _loc8_ = _loc4_ * _loc3_ - _loc5_ * _loc2_;
            this.m_J.linear1.Set(-_loc2_,-_loc3_);
            this.m_J.angular1 = -_loc8_;
            _loc15_ += _loc13_.m_invMass + _loc13_.m_invI * _loc8_ * _loc8_;
         }
         if(this.m_revolute2)
         {
            this.m_J.angular2 = -this.m_ratio;
            _loc15_ += this.m_ratio * this.m_ratio * _loc14_.m_invI;
         }
         else
         {
            _loc6_ = _loc12_.m_xf.R;
            _loc7_ = this.m_prismatic2.m_localXAxis1;
            _loc2_ = _loc6_.col1.x * _loc7_.x + _loc6_.col2.x * _loc7_.y;
            _loc3_ = _loc6_.col1.y * _loc7_.x + _loc6_.col2.y * _loc7_.y;
            _loc6_ = _loc14_.m_xf.R;
            _loc4_ = this.m_localAnchor2.x - _loc14_.m_sweep.localCenter.x;
            _loc5_ = this.m_localAnchor2.y - _loc14_.m_sweep.localCenter.y;
            _loc9_ = _loc6_.col1.x * _loc4_ + _loc6_.col2.x * _loc5_;
            _loc5_ = _loc6_.col1.y * _loc4_ + _loc6_.col2.y * _loc5_;
            _loc4_ = _loc9_;
            _loc8_ = _loc4_ * _loc3_ - _loc5_ * _loc2_;
            this.m_J.linear2.Set(-this.m_ratio * _loc2_,-this.m_ratio * _loc3_);
            this.m_J.angular2 = -this.m_ratio * _loc8_;
            _loc15_ += this.m_ratio * this.m_ratio * (_loc14_.m_invMass + _loc14_.m_invI * _loc8_ * _loc8_);
         }
         this.m_mass = 1 / _loc15_;
         if(param1.warmStarting)
         {
            _loc10_ = param1.dt * this.m_force;
            _loc13_.m_linearVelocity.x += _loc13_.m_invMass * _loc10_ * this.m_J.linear1.x;
            _loc13_.m_linearVelocity.y += _loc13_.m_invMass * _loc10_ * this.m_J.linear1.y;
            _loc13_.m_angularVelocity += _loc13_.m_invI * _loc10_ * this.m_J.angular1;
            _loc14_.m_linearVelocity.x += _loc14_.m_invMass * _loc10_ * this.m_J.linear2.x;
            _loc14_.m_linearVelocity.y += _loc14_.m_invMass * _loc10_ * this.m_J.linear2.y;
            _loc14_.m_angularVelocity += _loc14_.m_invI * _loc10_ * this.m_J.angular2;
         }
         else
         {
            this.m_force = 0;
         }
      }
      
      override public function SolveVelocityConstraints(param1:b2TimeStep) : void
      {
         var _loc2_:b2Body = m_body1;
         var _loc3_:b2Body = m_body2;
         var _loc4_:Number = this.m_J.Compute(_loc2_.m_linearVelocity,_loc2_.m_angularVelocity,_loc3_.m_linearVelocity,_loc3_.m_angularVelocity);
         var _loc5_:Number = -param1.inv_dt * this.m_mass * _loc4_;
         this.m_force += _loc5_;
         var _loc6_:Number = param1.dt * _loc5_;
         _loc2_.m_linearVelocity.x += _loc2_.m_invMass * _loc6_ * this.m_J.linear1.x;
         _loc2_.m_linearVelocity.y += _loc2_.m_invMass * _loc6_ * this.m_J.linear1.y;
         _loc2_.m_angularVelocity += _loc2_.m_invI * _loc6_ * this.m_J.angular1;
         _loc3_.m_linearVelocity.x += _loc3_.m_invMass * _loc6_ * this.m_J.linear2.x;
         _loc3_.m_linearVelocity.y += _loc3_.m_invMass * _loc6_ * this.m_J.linear2.y;
         _loc3_.m_angularVelocity += _loc3_.m_invI * _loc6_ * this.m_J.angular2;
      }
      
      override public function SolvePositionConstraints() : Boolean
      {
         var _loc1_:Number = NaN;
         var _loc2_:Number = NaN;
         var _loc3_:Number = 0;
         var _loc4_:b2Body = m_body1;
         var _loc5_:b2Body = m_body2;
         if(this.m_revolute1)
         {
            _loc1_ = this.m_revolute1.GetJointAngle();
         }
         else
         {
            _loc1_ = this.m_prismatic1.GetJointTranslation();
         }
         if(this.m_revolute2)
         {
            _loc2_ = this.m_revolute2.GetJointAngle();
         }
         else
         {
            _loc2_ = this.m_prismatic2.GetJointTranslation();
         }
         var _loc6_:Number = this.m_constant - (_loc1_ + this.m_ratio * _loc2_);
         var _loc7_:Number = -this.m_mass * _loc6_;
         _loc4_.m_sweep.c.x += _loc4_.m_invMass * _loc7_ * this.m_J.linear1.x;
         _loc4_.m_sweep.c.y += _loc4_.m_invMass * _loc7_ * this.m_J.linear1.y;
         _loc4_.m_sweep.a += _loc4_.m_invI * _loc7_ * this.m_J.angular1;
         _loc5_.m_sweep.c.x += _loc5_.m_invMass * _loc7_ * this.m_J.linear2.x;
         _loc5_.m_sweep.c.y += _loc5_.m_invMass * _loc7_ * this.m_J.linear2.y;
         _loc5_.m_sweep.a += _loc5_.m_invI * _loc7_ * this.m_J.angular2;
         _loc4_.SynchronizeTransform();
         _loc5_.SynchronizeTransform();
         return _loc3_ < b2Settings.b2_linearSlop;
      }
   }
}

